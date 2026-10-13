// v5 interface (DESIGN.md / Figma DgsPnJAG5xk2JUsTT7mz5D) against the browser preview mock.
import { test, expect } from "@playwright/test";

const open = async (page, query) => {
  await page.goto(`/?preview${query}`);
  await page.waitForTimeout(300);
};
const calls = (page) => page.evaluate(() => window.appearanceCalls.map((c) => c.event + (typeof c.data === "string" ? ":" + c.data : "")));
const tabs = (page) => page.locator(".tabbar .tab").allTextContents();

test("categories per place, Q/E only with more than one", async ({ page }) => {
  const expected = {
    ped: ["ANSIKT OG KROPP", "ANSIKTSJUSTERINGER", "DETALJER", "HÅR", "KLÆR", "ANNET", "TATOVERINGER"],
    new: ["ANSIKT OG KROPP", "ANSIKTSJUSTERINGER", "DETALJER", "HÅR", "KLÆR", "ANNET", "TATOVERINGER"],
    clothing: ["KLÆR", "ANNET"],
    job: ["KLÆR", "ANNET"],
    barber: ["DETALJER", "HÅR"],
    tattoo: ["TATOVERINGER"],
    surgeon: ["ANSIKT OG KROPP", "ANSIKTSJUSTERINGER"],
  };
  for (const [shop, list] of Object.entries(expected)) {
    await open(page, `&shop=${shop}`);
    expect(await tabs(page)).toEqual(list);
    await expect(page.locator(".key-box")).toHaveCount(list.length > 1 ? 2 : 0);
  }
  await open(page, "&shop=new");
  await page.getByRole("button", { name: "ANSIKT OG KROPP", exact: true }).click();
  await expect(page.getByLabel("KROPPSTYPE")).toHaveCount(0); // gender is chosen before the editor
  await expect(page.locator(".menu-title .back")).toHaveCount(0); // a new character cannot be discarded
});

test("Klær and Annet rows, camera only moves when the body area changes", async ({ page }) => {
  await open(page, "&shop=clothing");
  expect(await page.locator(".row .label").allTextContents()).toEqual([
    "HODEPLAGG", "MASKE", "OVERDEL", "UNDERTRØYE", "ARMER", "VEST", "BUKSER", "SKO",
  ]);
  for (const key of ["ArrowDown", "ArrowDown", "ArrowDown", "ArrowRight", "ArrowDown"]) await page.keyboard.press(key);
  await page.waitForTimeout(200);
  const cameras = (await calls(page)).filter((c) => c.startsWith("appearance_set_camera"));
  expect(cameras).toEqual(["appearance_set_camera:head", "appearance_set_camera:body"]);
  expect((await calls(page)).filter((c) => c === "appearance_change_component")).toHaveLength(1);
  await page.keyboard.press("e");
  expect(await page.locator(".row .label").allTextContents()).toEqual(["BRILLER", "ØREPYNT", "TILBEHØR", "KLOKKE", "ARMBÅND", "VESKE", "MERKER"]);
});

test("save band, waiting band after 0.6 s, no outfit name; discard band", async ({ page }) => {
  await open(page, "&shop=clothing&slow=1500");
  await page.waitForTimeout(1700);
  await page.keyboard.press("Tab");
  await expect(page.locator(".band-content h2")).toHaveText("LAGRE KARAKTEREN?");
  await page.keyboard.press("Escape");
  await expect(page.locator("[role=dialog]")).toHaveCount(0);
  await page.keyboard.press("Tab");
  await page.waitForTimeout(500);
  await page.keyboard.press("Enter");
  await page.waitForTimeout(300);
  await expect(page.locator(".wait-content")).toHaveCount(0);
  await page.waitForTimeout(500);
  await expect(page.locator(".wait-content h2")).toHaveText("LAGRER KARAKTER");
  const save = await page.evaluate(() => window.appearanceCalls.find((c) => c.event === "appearance_save").data);
  expect(save.outfitName).toBeUndefined();
  await open(page, "&shop=clothing");
  await page.keyboard.press("Escape");
  await expect(page.locator(".band-content h2")).toHaveText("FORKASTE ENDRINGENE?");
});

test("job wardrobe saves the job outfit", async ({ page }) => {
  await open(page, "&shop=job");
  await page.keyboard.press("Tab");
  await expect(page.locator(".band-content h2")).toHaveText("LAGRE JOBBANTREKKET?");
  await expect(page.locator(".band-content p")).toContainText("Politiet");
});

test("Detaljer expands colour and strength; Hår shows 64 colours", async ({ page }) => {
  await open(page, "&shop=barber");
  await page.keyboard.press("ArrowDown");
  await expect(page.locator(".strip").first()).toContainText("FARGE");
  await expect(page.locator(".slider .strip")).toContainText("STYRKE");
  await page.getByRole("button", { name: "HÅR", exact: true }).click();
  await expect(page.locator(".colors").first().locator(".swatch")).toHaveCount(64);
});

test("tattoo tick applies and pays as before", async ({ page }) => {
  await open(page, "&shop=tattoo");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await page.waitForTimeout(300);
  expect(await calls(page)).toContain("appearance_apply_tattoo");
  await expect(page.locator(".tick.checked")).toHaveCount(1);
  await expect(page.locator(".strip").nth(0)).toContainText("1 VALGT");
});

test("saved outfits: rename, delete, save, import errors, full", async ({ page }) => {
  await open(page, "&shop=outfits");
  await expect(page.locator(".outfits-title .sub")).toHaveText("5 AV 8 PLASSER");
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("r");
  await page.waitForTimeout(500);
  await page.keyboard.press("Control+a");
  await page.keyboard.type("Ny");
  await page.keyboard.press("Enter");
  await expect(page.locator(".outfit-name").first()).toHaveText("Ny");
  await page.keyboard.press("Delete");
  await page.waitForTimeout(500);
  await page.keyboard.press("Enter");
  await expect(page.locator(".outfits-title .sub")).toHaveText("4 AV 8 PLASSER");
  await page.locator(".save-box").click();
  await page.waitForTimeout(500);
  await page.keyboard.type("Sommer");
  await page.keyboard.press("Enter");
  await expect(page.locator(".outfit-name").last()).toHaveText("Sommer");
  await page.keyboard.press("v");
  await page.waitForTimeout(500);
  await page.keyboard.type("FEIL");
  await page.keyboard.press("Enter");
  await expect(page.locator(".band-content p")).toHaveText("Ugyldig kode.");
  await open(page, "&shop=outfits&outfits=10");
  await expect(page.locator(".outfits-title .sub")).toHaveText("10 AV 8 PLASSER");
  await expect(page.locator(".save-box")).toHaveCount(0);
  await expect(page.locator(".outfit-box")).toHaveCount(10); // nothing is hidden or removed
});

test("open hint bottom right, 48 px from the edges at 1080p", async ({ page }) => {
  await open(page, "&hint=clothing");
  const box = await page.locator(".open-hint").boundingBox();
  expect(Math.round(1920 - box.x - box.width)).toBe(48);
  expect(Math.round(1080 - box.y - box.height)).toBe(48);
  await expect(page.locator(".open-hint")).toContainText("ÅPNE KLESBUTIKK");
});

test("tattoo tab undresses the ped; leaving it puts the editor's clothes back", async ({ page }) => {
  await open(page, "&shop=ped");
  await page.getByRole("button", { name: "TATOVERINGER", exact: true }).click();
  await page.getByRole("button", { name: "KLÆR", exact: true }).click();
  await page.waitForTimeout(200);
  const undress = await page.evaluate(() => window.appearanceCalls.filter((c) => c.event === "appearance_undress").map((c) => c.data));
  expect(undress[0]).toEqual({ undress: true });
  expect(Array.isArray(undress[1].components) && Array.isArray(undress[1].props)).toBe(true);
  await open(page, "&shop=tattoo");
  expect(await page.evaluate(() => window.appearanceCalls.filter((c) => c.event === "appearance_undress").map((c) => c.data))).toEqual([{ undress: true }]);
});

test("double-click a number to type it; Esc cancels, too high picks the last", async ({ page }) => {
  await open(page, "&shop=clothing");
  const value = (name) => page.locator(".row", { hasText: name }).locator(".value");
  await value("OVERDEL").dblclick();
  await page.keyboard.type("25");
  await page.keyboard.press("Enter");
  await expect(value("OVERDEL")).toHaveText("25 / 87");
  await value("SKO").dblclick();
  await page.keyboard.type("50");
  await page.keyboard.press("Escape");
  await expect(value("SKO")).toHaveText("0 / 98");
  await expect(page.locator(".band")).toHaveCount(0);
  await value("HODEPLAGG").dblclick();
  await page.keyboard.type("999");
  await page.keyboard.press("Enter");
  await expect(value("HODEPLAGG")).toHaveText("142 / 142");
});

test("camera: drag with the mouse turns and moves along the body, scroll zooms, click does nothing", async ({ page }) => {
  await open(page, "&shop=clothing");
  await page.evaluate(() => (window.appearanceCalls.length = 0));
  await page.mouse.move(1100, 500);
  await page.mouse.down();
  await page.mouse.move(1160, 540, { steps: 4 });
  await page.mouse.up();
  await page.mouse.click(1100, 500);
  await page.mouse.wheel(0, 120);
  await page.waitForTimeout(100);
  const modes = await page.evaluate(() => window.appearanceCalls.filter((c) => c.event === "appearance_camera_input").map((c) => c.data.mode));
  expect([...new Set(modes)]).toEqual(["drag", "zoom"]);
});
