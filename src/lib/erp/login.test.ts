import { describe, expect, it } from "vitest";
import { emailToLogin, isValidUsername, loginToEmail } from "./login";
import { nextOrderStage, nextStage } from "./stages";

describe("staff login", () => {
  it("maps a plain username to an internal email", () => expect(loginToEmail(" Ahmed ")).toBe("ahmed@staff.local"));
  it("keeps real emails", () => expect(loginToEmail("a@b.com")).toBe("a@b.com"));
  it("shows the username back", () => expect(emailToLogin("ahmed@staff.local")).toBe("ahmed"));
  it("rejects too-short usernames", () => expect(isValidUsername("ab")).toBe(false));
  it("accepts phone numbers as usernames", () => expect(isValidUsername("777123456")).toBe(true));
});

describe("production stages", () => {
  it("planned order starts at the first stage", () => expect(nextStage(null)).toBe("النجارة"));
  it("moves to the following stage", () => expect(nextStage("النجارة")).toBe("التجميع"));
  it("stage order is carpentry, assembly, sanding, painting, finishing", () => expect(["النجارة", "التجميع", "الصنفرة", "الدهان"].map((s) => nextStage(s))).toEqual(["التجميع", "الصنفرة", "الدهان", "التشطيب"]));
  it("last stage has no next", () => expect(nextStage("التشطيب")).toBeNull());
  it("semi-finished parts finish after carpentry", () => expect(nextOrderStage("النجارة", "direct", "semi")).toBeNull());
  it("assembly orders start at assembly", () => expect(nextOrderStage(null, "assembly", "finished")).toBe("التجميع"));
});
