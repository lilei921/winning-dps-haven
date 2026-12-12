"""将 POC 使用的 Swagger 2.0 快照确定性转换为 OpenAPI 3.0.3。

仅用于本地 Restish 兼容性验证，不代表产品已经修正对外路由或认证契约。
"""

import copy
import json
from pathlib import Path


HTTP_METHODS = {"get", "put", "post", "delete", "options", "head", "patch"}


def rewrite_refs(value):
    """递归迁移 definitions 引用，其余字段和值保持不变。"""
    if isinstance(value, dict):
        return {
            key: (
                item.replace("#/definitions/", "#/components/schemas/")
                if key == "$ref" and isinstance(item, str)
                else rewrite_refs(item)
            )
            for key, item in value.items()
        }
    if isinstance(value, list):
        return [rewrite_refs(item) for item in value]
    return value


def parameter_schema(parameter):
    """提取 Swagger 非 Body 参数的 Schema。"""
    keys = (
        "type", "format", "items", "enum", "default", "maximum", "exclusiveMaximum",
        "minimum", "exclusiveMinimum", "maxLength", "minLength", "pattern", "maxItems",
        "minItems", "uniqueItems", "multipleOf",
    )
    schema = {key: rewrite_refs(parameter[key]) for key in keys if key in parameter}
    return schema or {"type": "string"}


def convert_parameter(parameter, consumes):
    """转换普通参数或 Body 参数；formData 由调用方聚合。"""
    if parameter.get("in") == "body":
        return None, {
            "description": parameter.get("description", ""),
            "required": parameter.get("required", False),
            "content": {
                media_type: {"schema": rewrite_refs(parameter.get("schema", {}))}
                for media_type in consumes
            },
        }

    result = {
        key: rewrite_refs(parameter[key])
        for key in ("name", "in", "description", "required") if key in parameter
    }
    result["schema"] = parameter_schema(parameter)
    if parameter.get("collectionFormat") == "multi":
        result["explode"] = True
    return result, None


def convert_form_data(parameters, consumes):
    """将 formData 参数转换为单一 requestBody。"""
    properties = {}
    required = []
    for parameter in parameters:
        properties[parameter["name"]] = parameter_schema(parameter)
        if "description" in parameter:
            properties[parameter["name"]]["description"] = parameter["description"]
        if parameter.get("required"):
            required.append(parameter["name"])
    schema = {"type": "object", "properties": properties}
    if required:
        schema["required"] = required
    media_type = "multipart/form-data" if any(
        parameter.get("type") == "file" for parameter in parameters
    ) else "application/x-www-form-urlencoded"
    if media_type not in consumes:
        consumes = [media_type]
    body = {"content": {item: {"schema": schema} for item in consumes}}
    if required:
        body["required"] = True
    return body


def convert_response(response, produces):
    """将响应 Schema 和 Header 转换为 OpenAPI 3 结构。"""
    result = {
        key: rewrite_refs(value)
        for key, value in response.items()
        if key not in {"schema", "examples", "headers"}
    }
    if "schema" in response:
        result["content"] = {
            media_type: {"schema": rewrite_refs(response["schema"])}
            for media_type in produces
        }
        for media_type, example in response.get("examples", {}).items():
            result["content"].setdefault(media_type, {})["example"] = example
    if "headers" in response:
        result["headers"] = {}
        for name, header in response["headers"].items():
            converted = {
                key: rewrite_refs(value)
                for key, value in header.items() if key == "description"
            }
            converted["schema"] = parameter_schema(header)
            result["headers"][name] = converted
    return result


def convert(source):
    """转换单个 Swagger 文档，不修改传入对象。"""
    source = copy.deepcopy(source)
    if source.get("swagger") != "2.0":
        raise ValueError("仅支持 Swagger 2.0 输入")

    result = {"openapi": "3.0.3", "info": source["info"]}
    for key in ("tags", "externalDocs", "security"):
        if key in source:
            result[key] = rewrite_refs(source[key])

    if "host" in source:
        scheme = source.get("schemes", ["http"])[0]
        result["servers"] = [{"url": f"{scheme}://{source['host']}{source.get('basePath', '')}"}]
    elif "basePath" in source:
        result["servers"] = [{"url": source["basePath"]}]

    result["paths"] = {}
    for path, path_item in source.get("paths", {}).items():
        converted_path = {}
        common_parameters = path_item.get("parameters", [])
        for key, value in path_item.items():
            if key not in HTTP_METHODS and key != "parameters":
                converted_path[key] = rewrite_refs(value)
        for method in HTTP_METHODS & path_item.keys():
            operation = path_item[method]
            converted = {
                key: rewrite_refs(value)
                for key, value in operation.items()
                if key not in {"parameters", "responses", "consumes", "produces", "schemes"}
            }
            consumes = operation.get("consumes", source.get("consumes", ["application/json"]))
            produces = operation.get("produces", source.get("produces", ["application/json"]))
            parameters = []
            request_body = None
            merged = common_parameters + operation.get("parameters", [])
            form_data = [item for item in merged if item.get("in") == "formData"]
            for parameter in merged:
                if parameter.get("in") == "formData":
                    continue
                converted_parameter, converted_body = convert_parameter(parameter, consumes)
                if converted_parameter:
                    parameters.append(converted_parameter)
                if converted_body:
                    request_body = converted_body
            if form_data:
                request_body = convert_form_data(form_data, consumes)
            if parameters:
                converted["parameters"] = parameters
            if request_body:
                converted["requestBody"] = request_body
            converted["responses"] = {
                status: convert_response(response, produces)
                for status, response in operation.get("responses", {}).items()
            }
            converted_path[method] = converted
        result["paths"][path] = converted_path

    result["components"] = {"schemas": rewrite_refs(source.get("definitions", {}))}
    if "securityDefinitions" in source:
        security_schemes = {}
        for name, scheme in source["securityDefinitions"].items():
            converted = rewrite_refs(scheme)
            if converted.get("type") == "basic":
                converted = {"type": "http", "scheme": "basic"}
            security_schemes[name] = converted
        result["components"]["securitySchemes"] = security_schemes
    return result


def main():
    root = Path(__file__).resolve().parents[3]
    source_path = root / "08-knowledge/df/frame-openapi/openapi/swagger.json"
    target_path = Path(__file__).resolve().parent / "generated/frame-openapi-3.json"
    source = json.loads(source_path.read_text(encoding="utf-8"))
    converted = convert(source)
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.write_text(
        json.dumps(converted, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Swagger 2.0 -> OpenAPI {converted['openapi']}")
    print(f"Paths: {len(converted['paths'])}; Schemas: {len(converted['components']['schemas'])}")
    print(target_path)


if __name__ == "__main__":
    main()
