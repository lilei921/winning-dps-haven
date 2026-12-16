"""Generate BI discovery contracts using the existing Swagger 2 converter.

Maintenance only: provide the source directory, existing converter and output
directory explicitly. Runtime uses the generated files bundled with the Skill.
"""
import argparse
import importlib.util
import json
import re
from pathlib import Path

METHODS = {"get", "put", "post", "delete", "options", "head", "patch"}


def generate(source, converter):
    if source.get("swagger") != "2.0":
        raise ValueError("Expected Swagger 2.0")
    names = {
        name: re.sub(r"[^A-Za-z0-9_.-]", lambda m: f"_u{ord(m[0]):04x}_", name)
        for name in source.get("definitions", {})
    }
    if len(set(names.values())) != len(names):
        raise ValueError("Schema name collision")

    def normalize(value):
        if isinstance(value, list):
            return [normalize(item) for item in value]
        if not isinstance(value, dict):
            return value
        result = {key: normalize(item) for key, item in value.items()
                  if not (key == "originalRef" and "$ref" in value)}
        ref = result.get("$ref")
        if isinstance(ref, str) and ref.startswith("#/components/schemas/"):
            result["$ref"] = "#/components/schemas/" + names[ref.split("/", 3)[-1]]
        if result.get("type") == "file":
            result.update(type="string", format="binary")
        return result

    result = normalize(converter.convert(source))
    result["components"]["schemas"] = {
        names[key]: schema for key, schema in result["components"]["schemas"].items()
    }
    # Source hosts are internal deployment snapshots, not the task's gateway.
    result["servers"] = [{"url": "http://127.0.0.1:1"}]
    result["x-haven-discovery-only"] = True

    def normalize_security(obj):
        for requirement in obj.get("security", []):
            for name in requirement:
                scheme = result["components"].get("securitySchemes", {}).get(name, {})
                if scheme.get("type") in ("apiKey", "http"):
                    requirement[name] = []

    normalize_security(result)
    for path, item in result["paths"].items():
        for method in METHODS.intersection(item):
            operation = item[method]
            normalize_security(operation)
            source_operation = source["paths"][path][method]
            parameters = source["paths"][path].get("parameters", []) + source_operation.get("parameters", [])
            params = {(p["name"], p["in"]): p for p in parameters}
            for p in operation.get("parameters", []):
                original = params[(p["name"], p["in"])]
                if p["in"] == "query" and "allowEmptyValue" in original:
                    p["allowEmptyValue"] = original["allowEmptyValue"]
            form = [p for p in parameters if p.get("in") == "formData"]
            if any(p.get("type") == "file" or p.get("items", {}).get("type") == "file" for p in form):
                # Swagger sometimes advertises JSON even for repeated file parts.
                content = operation["requestBody"]["content"]
                schema = next(iter(content.values()))["schema"]
                operation["requestBody"]["content"] = {"multipart/form-data": {"schema": schema}}
    return result


def path_parameter_issues(document):
    """Report invalid path placeholders/parameters per operation."""
    issues = []
    for path, item in sorted(document["paths"].items()):
        placeholders = set(re.findall(r"\{([^{}]+)\}", path))
        for method in sorted(METHODS.intersection(item)):
            operation = item[method]
            # Operation-level parameters override path-level parameters.
            params = {
                param["name"]: param
                for param in item.get("parameters", []) + operation.get("parameters", [])
                if param.get("in") == "path"
            }
            for name in sorted(placeholders - params.keys()):
                issues.append((method.upper(), path, f"missing path parameter: {name}"))
            for name in sorted(params.keys() - placeholders):
                issues.append((method.upper(), path, f"path parameter has no placeholder: {name}"))
            for name, param in sorted(params.items()):
                if param.get("required") is not True:
                    issues.append((method.upper(), path, f"path parameter must be required: {name}"))
    return issues


def verify(source, result):
    """Check the operation inventory, parameter types and local schema references."""
    if set(source["paths"]) != set(result["paths"]):
        raise ValueError("Path inventory changed")
    schemas = result["components"]["schemas"]
    if len(source["definitions"]) != len(schemas):
        raise ValueError("Schema inventory changed")

    def walk(value):
        if isinstance(value, dict):
            if "$ref" in value and value["$ref"].startswith("#/components/schemas/"):
                if value["$ref"].split("/", 3)[-1] not in schemas:
                    raise ValueError("Unresolved schema reference: " + value["$ref"])
            if value.get("type") == "file":
                raise ValueError("Unconverted Swagger file type")
            for item in value.values():
                walk(item)
        elif isinstance(value, list):
            for item in value:
                walk(item)

    walk(result)
    count = 0
    for path, item in source["paths"].items():
        converted = result["paths"][path]
        if METHODS.intersection(item) != METHODS.intersection(converted):
            raise ValueError("HTTP methods changed: " + path)
        for method in METHODS.intersection(item):
            original, actual = item[method], converted[method]
            if original["operationId"] != actual["operationId"] or set(original["responses"]) != set(actual["responses"]):
                raise ValueError("Operation or response inventory changed: " + path)
            params = {(p["name"], p["in"]): p for p in actual.get("parameters", [])}
            for param in item.get("parameters", []) + original.get("parameters", []):
                if param["in"] == "body":
                    if actual["requestBody"]["required"] != param.get("required", False):
                        raise ValueError("Body requirement changed: " + path)
                elif param["in"] == "formData":
                    if param.get("type") == "file" or param.get("items", {}).get("type") == "file":
                        if "multipart/form-data" not in actual["requestBody"]["content"]:
                            raise ValueError("File upload must use multipart: " + path)
                else:
                    target = params[(param["name"], param["in"])]
                    if target.get("required", False) != param.get("required", False):
                        raise ValueError("Parameter requirement changed: " + path)
                    for key in ("type", "format", "enum", "default"):
                        if key in param and target["schema"].get(key) != param[key]:
                            raise ValueError("Parameter field changed: " + path)
            count += 1
    # Preserve and report source defects; never invent a corrected route.
    source_issues = path_parameter_issues(source)
    derived_issues = path_parameter_issues(result)
    if source_issues != derived_issues:
        raise ValueError("Path parameter diagnostics changed during conversion: "
                         + repr({"source": source_issues, "derived": derived_issues}))
    return count, derived_issues


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--source-dir", type=Path, required=True)
    p.add_argument("--converter", type=Path, required=True)
    p.add_argument("--output-dir", type=Path, required=True)
    p.add_argument("--check", action="store_true", help="Compare generated bytes with existing snapshots")
    args = p.parse_args()
    spec = importlib.util.spec_from_file_location("swagger_converter", args.converter)
    converter = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(converter)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    for service in ("metric", "server"):
        source = json.loads((args.source_dir / f"{service}-openapi/openapi/swagger.json").read_text(encoding="utf-8"))
        result = generate(source, converter)
        target = args.output_dir / f"{service}.openapi.json"
        count, path_issues = verify(source, result)
        encoded = (json.dumps(result, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n").encode("utf-8")
        if args.check:
            if target.read_bytes() != encoded:
                raise ValueError("Generated contract differs: " + str(target))
        else:
            target.write_bytes(encoded)
        print(f"{target}: inventory/reference PASS; {count} operations, "
              f"{len(result['components']['schemas'])} schemas")
        if path_issues:
            affected = len({(method, path) for method, path, _ in path_issues})
            print(f"  Path parameter validity: FAIL ({affected} operations; inherited source issues)")
            for method, path, issue in path_issues:
                print(f"    {method} {path}: {issue}")
        else:
            print("  Path parameter validity: PASS")


if __name__ == "__main__":
    main()
