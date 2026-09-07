import { test, expect } from "@playwright/test";
test.beforeEach(async ({ page }) => {
  await page.goto("/?preview");
  await expect(
    page.getByRole("button", { name: "CLOTHING", exact: true }),
  ).toBeVisible();
});
test("Q/E are non-clickable hints and keyboard switches all six categories", async ({
  page,
}) => {
  await expect(page.locator(".key-hint")).toHaveCount(2);
  await expect(page.locator(".key-hint button")).toHaveCount(0);
  const expected = [
    "TATTOOS",
    "FACE & BODY",
    "FACE ADJUSTMENTS",
    "OVERLAYS",
    "HAIR",
    "APPAREL",
  ];
  for (const text of expected) {
    await page.keyboard.press("e");
    await expect(page.locator(".top-nav .active")).toHaveText(text);
  }
  await page.keyboard.press("q");
  await expect(page.locator(".top-nav .active")).toHaveText("HAIR");
});
test("all apparel submenus open, item/texture callbacks preserve selected state", async ({
  page,
}) => {
  await page.getByRole("button", { name: "CLOTHING", exact: true }).click();
  await page.getByRole("button", { name: "TOPS", exact: true }).click();
  await expect(page.locator(".left-panel [data-tile]")).toHaveCount(45);
  await page
    .locator(".left-panel [data-tile]")
    .filter({ hasText: "ITEM 5" })
    .click();
  await expect(page.locator(".left-panel [data-tile].selected")).toContainText(
    "ITEM 5",
  );
  await page
    .locator(".right-panel [data-tile]")
    .filter({ hasText: /TEXTURE 3$/ })
    .click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls
            .filter((c) => c.event === "appearance_change_component")
            .at(-1)?.data,
      ),
    )
    .toEqual({ component_id: 11, drawable: 5, texture: 3 });
  await page
    .getByRole("button", { name: "UNDERSHIRTS", exact: true })
    .last()
    .click();
  await expect(page.locator(".right-panel .accordion").first()).toContainText(
    "UNDERSHIRTS",
  );
  await page.getByRole("textbox").fill("eq");
  await expect(page.locator(".top-nav .active")).toHaveText("APPAREL");
  await page.keyboard.press("Escape");
  await page.keyboard.press("Escape");
  await expect(
    page.getByRole("button", { name: "TOPS", exact: true }),
  ).toBeVisible();
});
test("save and discard require deliberate confirmation and Escape honors first-character restrictions", async ({
  page,
}) => {
  await page.keyboard.press("Tab");
  await expect(page.getByRole("dialog")).toBeVisible();
  await page.getByRole("button", { name: "CANCEL", exact: true }).click();
  await page.keyboard.press("Escape");
  await expect(page.getByRole("dialog")).toContainText("DISCARD CHANGES?");
  await page.getByRole("button", { name: "DISCARD", exact: true }).click();
  await expect(page.locator(".appearance")).toHaveCount(0);
  await expect
    .poll(() => page.evaluate(() => window.appearanceCalls.at(-1)?.event))
    .toBe("appearance_exit");
});
test("face controls, hair and tattoos reach their corresponding NUI handlers", async ({
  page,
}) => {
  await page
    .getByRole("button", { name: "FACE ADJUSTMENTS", exact: true })
    .click();
  await page.getByRole("button", { name: "NOSE", exact: true }).click();
  await page.getByRole("slider", { name: "WIDTH", exact: true }).fill("0.5");
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls.find(
            (c) => c.event === "appearance_change_face_feature",
          )?.data.noseWidth,
      ),
    )
    .toBe(0.5);
  await page.getByRole("button", { name: "HAIR", exact: true }).click();
  await page.getByRole("button", { name: "HAIRSTYLES", exact: true }).click();
  await page.locator(".left-panel [data-tile]").nth(4).click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls.find(
            (c) => c.event === "appearance_change_hair",
          )?.data.style,
      ),
    )
    .toBe(4);
  await page.getByRole("button", { name: "TATTOOS", exact: true }).click();
  await page.getByRole("button", { name: "TORSO", exact: true }).click();
  await page.locator(".left-panel [data-tile]").first().click();
  await expect(
    page.getByRole("button", { name: "APPLY · $100" }),
  ).toBeVisible();
  await page.getByRole("button", { name: "APPLY · $100" }).click();
  await page.locator("[data-modal-confirm]").click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls.find(
            (c) => c.event === "appearance_apply_tattoo",
          )?.data.updatedTattoos.ZONE_TORSO.length,
      ),
    )
    .toBe(1);
});
test("hidden outside FiveM unless preview explicitly requested, no render errors", async ({
  page,
}) => {
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await page.goto("/");
  await expect(page.locator(".appearance")).toHaveCount(0);
  expect(errors).toEqual([]);
});
test("restricted shop skips forbidden sections and cannot discard a new character", async ({
  page,
}) => {
  await page.evaluate(() => {
    const original = window.appearanceMock;
    window.appearanceMock = (event, data) => {
      const result = original(event, data);
      if (event === "appearance_get_data")
        result.config = {
          components: true,
          props: true,
          headOverlays: false,
          enableExit: false,
          hasTracker: true,
          componentConfig: { jackets: false },
        };
      return result;
    };
    window.postMessage({ type: "appearance_display" }, "*");
  });
  await expect(
    page.getByRole("button", { name: "HAIR", exact: true }),
  ).toBeDisabled();
  await page.keyboard.press("e");
  await expect(page.locator(".top-nav .active")).toHaveText("APPAREL");
  await page.keyboard.press("Escape");
  await expect(page.getByRole("dialog")).toHaveCount(0);
  await page.getByRole("button", { name: "CLOTHING", exact: true }).click();
  await expect(
    page.getByRole("button", { name: "TOPS", exact: true }),
  ).toHaveCount(0);
});
test("a failed save leaves the editor open and allows retry", async ({
  page,
}) => {
  await page.evaluate(() => {
    const original = window.appearanceMock;
    window.appearanceMock = (event, data) =>
      event === "appearance_save"
        ? Promise.reject(new Error("offline"))
        : original(event, data);
  });
  await page.keyboard.press("Tab");
  await page.locator("[data-modal-confirm]").click();
  await expect(page.getByRole("alert")).toBeVisible();
  await expect(page.getByRole("dialog")).toBeVisible();
  await expect(page.locator("[data-modal-confirm]")).toBeEnabled();
});
test("every category and its first subsection render without runtime errors", async ({
  page,
}) => {
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  for (const category of [
    "FACE & BODY",
    "FACE ADJUSTMENTS",
    "OVERLAYS",
    "HAIR",
    "TATTOOS",
  ]) {
    await page.getByRole("button", { name: category, exact: true }).click();
    await page.locator(".menu-list button").first().click();
    await expect(page.locator(".scroll-content")).not.toBeEmpty();
  }
  expect(errors).toEqual([]);
});

test("server rejection keeps checkout open and named outfit can then be saved", async ({
  page,
}) => {
  await page.evaluate(() => {
    const original = window.appearanceMock;
    window.appearanceMock = (event, data) => {
      if (event === "appearance_save") {
        window.appearanceCalls.push({ event, data });
        return window.allowCheckout
          ? { ok: true }
          : { ok: false, error: "funds" };
      }
      const result = original(event, data);
      if (event === "appearance_get_data") result.config.reactCheckout = true;
      return result;
    };
    window.postMessage({ type: "appearance_display" }, "*");
  });
  await page.keyboard.press("Tab");
  await page.getByPlaceholder("Outfit name").fill("Evening");
  await page.locator("[data-modal-confirm]").click();
  await expect(page.getByRole("alert")).toContainText("enough cash");
  await expect(page.getByRole("dialog")).toBeVisible();
  await page.evaluate(() => {
    window.allowCheckout = true;
  });
  await page.locator("[data-modal-confirm]").click();
  await expect(page.locator(".appearance")).toHaveCount(0);
  expect(
    await page.evaluate(() => window.appearanceCalls.at(-1).data.outfitName),
  ).toBe("Evening");
  expect(
    await page.evaluate(
      () => window.appearanceCalls.at(-1).data.appearance.model,
    ),
  ).toBe("mp_m_freemode_01");
});

test("changing a component does not fade the controls or hide items without photos", async ({
  page,
}) => {
  await page.evaluate(() => {
    const original = window.appearanceMock;
    window.appearanceMock = (event, data) =>
      event === "appearance_change_component"
        ? new Promise((resolve) => {
            window.finishComponent = () => resolve(original(event, data));
          })
        : original(event, data);
  });
  await page.getByRole("button", { name: "CLOTHING", exact: true }).click();
  await page.getByRole("button", { name: "TOPS", exact: true }).click();
  const tile = page.locator(".left-panel [data-tile]").nth(2);
  await tile.click();
  await expect(tile).toBeDisabled();
  await expect(tile).toHaveCSS("opacity", "1");
  await expect(
    page.getByRole("button", { name: "APPAREL", exact: true }),
  ).toHaveCSS("opacity", "1");
  await expect(page.locator(".left-panel [data-tile]")).toHaveCount(45);
  await page.evaluate(() => window.finishComponent());
  await expect(tile).toBeEnabled();
});
