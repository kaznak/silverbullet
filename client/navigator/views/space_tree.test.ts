import { expect, test } from "vitest";
import { withFolderRows, withManualExpand } from "./space_tree.ts";

const names = (rows: { name: string; isFolder?: boolean }[]) =>
  rows.map(({ name, isFolder }) => (isFolder ? `${name}/` : name));

test("only folders nothing else shows get a row of their own", () => {
  const contents = [{ name: "Projects/Plan" }, { name: "index" }];
  expect(
    names(withFolderRows(contents, ["Projects", "Archive", "Raw", "Raw/2026"])),
  ).toEqual(["Projects/Plan", "index", "Archive/", "Raw/2026/"]);
});

test("a page heading an empty folder is marked as one", () => {
  const contents = [{ name: "Journal", ref: "Journal" }];
  expect(withFolderRows(contents, ["Journal"])).toEqual([
    { name: "Journal", ref: "Journal", isFolder: true },
  ]);
});

test("without folders the contents pass through untouched", () => {
  const contents = [{ name: "index" }];
  expect(withFolderRows(contents, [])).toBe(contents);
});

test("folders marked [expand: manual] are flagged, given a row if they have none", () => {
  const rows = [
    { name: "Literature", ref: "Literature" },
    { name: "Literature/Paper" },
    { name: "Inbox/Note" },
    { name: "index" },
  ];
  const attributes = new Map<string, Record<string, string>>([
    ["Literature", { expand: "manual" }],
    ["Inbox", { expand: "manual" }],
    ["Gone", { expand: "manual" }],
    ["index", { icon: "home" }],
  ]);
  expect(withManualExpand(rows, attributes)).toEqual([
    { name: "Literature", ref: "Literature", manualExpand: true },
    { name: "Literature/Paper" },
    { name: "Inbox/Note" },
    { name: "index" },
    { name: "Inbox", isFolder: true, manualExpand: true },
  ]);
});

test("without [expand: manual] the rows are left as they are", () => {
  const rows = [{ name: "Notes/Plan" }];
  expect(withManualExpand(rows, new Map([["Notes", { hide: "true" }]]))).toBe(
    rows,
  );
});

test("a page decoration marks its folder too", () => {
  const rows = [
    { name: "Journal", pageDecoration: { tree: { expand: "manual" } } },
    { name: "Journal/2026-12-17" },
  ];
  expect(withManualExpand(rows, new Map())).toEqual([
    {
      name: "Journal",
      pageDecoration: { tree: { expand: "manual" } },
      manualExpand: true,
    },
    { name: "Journal/2026-12-17" },
  ]);
});
