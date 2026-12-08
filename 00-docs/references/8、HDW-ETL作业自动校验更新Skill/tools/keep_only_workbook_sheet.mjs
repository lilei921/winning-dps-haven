import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 1) {
    if (!argv[i].startsWith("--")) continue;
    args[argv[i].slice(2)] = argv[i + 1];
    i += 1;
  }
  return args;
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output || !args.sheet) {
  throw new Error("--input, --output and --sheet are required");
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheetNames = workbook.worksheets.items.map((sheet) => sheet.name);
if (!sheetNames.includes(args.sheet)) {
  throw new Error(`Sheet not found: ${args.sheet}`);
}

for (const name of sheetNames) {
  if (name !== args.sheet) {
    workbook.worksheets.getItem(name).delete();
  }
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      output: args.output,
      beforeSheets: sheetNames,
      afterSheets: workbook.worksheets.items.map((sheet) => sheet.name),
      formulaErrors: errors.ndjson,
    },
    null,
    2,
  ),
);
