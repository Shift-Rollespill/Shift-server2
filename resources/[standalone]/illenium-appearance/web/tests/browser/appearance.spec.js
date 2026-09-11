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
    .filter({ hasText: "Top #5" })
    .click();
  await expect(page.locator(".left-panel [data-tile].selected")).toContainText(
    "Top #5",
  );
  await page
    .locator(".right-panel [data-tile]")
    .filter({ hasText: /TEXTURE #3$/ })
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

test("heritage uses native portraits and eye cards select the actual eye color", async ({
  page,
}) => {
  await page.getByRole("button", { name: "FACE & BODY", exact: true }).click();
  await page.getByRole("button", { name: "FACE", exact: true }).click();
  await expect(
    page.getByRole("button", { name: "PARENT A", exact: true }).locator("img"),
  ).toHaveAttribute("src", /nui-img\/char_creator_portraits\//);
  await page.getByRole("button", { name: "PARENT A", exact: true }).click();
  await expect(page.locator(".parent-grid button")).toHaveCount(46);
  await page.getByRole("button", { name: "PARENT 3", exact: true }).click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls.find(
            (c) => c.event === "appearance_change_head_blend",
          )?.data.shapeFirst,
      ),
    )
    .toBe(3);
  await page.getByRole("button", { name: "PARENT B", exact: true }).click();
  await expect(page.locator(".parent-grid button")).toHaveCount(46);
  await page.getByRole("button", { name: "PARENT 22", exact: true }).click();
  await page.locator(".icon-rail").getByRole("button",{name:"EYE COLOR",exact:true}).click();
  await page.locator(".left-panel [data-tile]").nth(4).click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls.find(
            (c) => c.event === "appearance_change_eye_color",
          )?.data,
      ),
    )
    .toBe(4);
});
test("camera uses middle pan, right orbit, wheel zoom, left focus and feet preset", async ({
  page,
}) => {
  await page.mouse.move(1000, 500);
  await page.mouse.down({ button: "middle" });
  await page.mouse.move(1030, 520, { steps: 3 });
  await page.mouse.up({ button: "middle" });
  await page.mouse.down({ button: "right" });
  await page.mouse.move(1090, 540, { steps: 3 });
  await page.mouse.up({ button: "right" });
  await page.mouse.wheel(0, 100);
  await page.mouse.click(1050, 500);
  await expect
    .poll(() =>
      page.evaluate(() => [
        ...new Set(
          window.appearanceCalls
            .filter((c) => c.event === "appearance_camera_input")
            .map((c) => c.data.mode),
        ),
      ]),
    )
    .toEqual(expect.arrayContaining(["pan", "rotate", "zoom", "focus"]));
  await page.getByRole("button", { name: "CLOTHING", exact: true }).click();
  await page.getByRole("button", { name: "SHOES", exact: true }).click();
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          window.appearanceCalls
            .filter((c) => c.event === "appearance_set_camera")
            .at(-1)?.data,
      ),
    )
    .toBe("feet");
});

test("entrance slides run on opening only and camera hints identify native mouse controls", async ({
  page,
}) => {
  await expect(page.locator(".appearance")).not.toHaveClass(/opening/, {
    timeout: 3000,
  });
  await page.getByRole("button", { name: "FACE & BODY", exact: true }).click();
  await page.getByRole("button", { name: "FACE", exact: true }).click();
  await expect(page.locator(".top-nav")).toHaveCSS("animation-name", "none");
  expect(
    await page
      .locator("[data-native-control]")
      .evaluateAll((els) => els.map((el) => Number(el.dataset.nativeControl))),
  ).toEqual([348, 238, 241, 237]);
  await page.evaluate(() =>
    window.postMessage({ type: "appearance_hide" }, "*"),
  );
  await expect(page.locator(".appearance")).toHaveCount(0);
  await page.evaluate(() =>
    window.postMessage({ type: "appearance_display" }, "*"),
  );
  await expect(page.locator(".top-nav")).toHaveCSS(
    "animation-name",
    "appearance-enter-left",
  );
  await expect(page.locator(".checkout")).toHaveCSS(
    "animation-name",
    "appearance-enter-right",
  );
  await expect(page.locator(".appearance")).not.toHaveClass(/opening/, {
    timeout: 3000,
  });
});

test('reference menus use cards, omit balances and animate on close', async ({page})=>{
 await expect(page.locator('.balances')).toHaveCount(0);
 await page.getByRole('button',{name:'FACE & BODY',exact:true}).click();
 await expect(page.getByRole('button',{name:'SKIN',exact:true})).toHaveCount(1);
 await page.getByRole('button',{name:'HAIR',exact:true}).click();
 await expect(page.getByRole('button',{name:'HAIR COLOR',exact:true})).toHaveCount(0);
 await expect(page.getByRole('button',{name:'HIGHLIGHTS',exact:true})).toHaveCount(0);
 await page.getByRole('button',{name:'OVERLAYS',exact:true}).click();
 await page.getByRole('button',{name:'BLEMISHES',exact:true}).click();
 await expect(page.locator('.left-panel [data-tile]')).toHaveCount(12);
 await page.locator('.left-panel [data-tile]').filter({hasText:'BLEMISHES #3'}).click();
 await expect.poll(()=>page.evaluate(()=>window.appearanceCalls.filter(c=>c.event==='appearance_change_head_overlay').at(-1)?.data.blemishes.style)).toBe(3);
 await page.evaluate(()=>window.postMessage({type:'appearance_closing'},'*'));
 await expect(page.locator('.appearance')).toHaveClass(/closing/);
 await expect(page.locator('.left-panel')).toHaveCSS('animation-direction','reverse');
 await expect(page.locator('.checkout')).toHaveCSS('animation-direction','reverse');
});

test('shop prices vary by drawable and changing only texture is free',async({page})=>{
 await page.evaluate(()=>{
  const old=window.appearanceMock;
  window.appearanceMock=(event,data)=>{
   if(event==='appearance_get_context')return {...old(event,data),shopCost:0,pricing:{components:{11:85},props:{},variationStep:5,items:{}},baseline:old('appearance_get_data').appearanceData,rules:{allowed:{components:{11:[1,2]}},items:{components:{11:{2:40}}}}};
   return old(event,data);
  };
  window.postMessage({type:'appearance_display'},'*');
 });
 await page.getByRole('button',{name:'CLOTHING',exact:true}).click();
 await page.getByRole('button',{name:'TOPS',exact:true}).click();
 await expect(page.locator('.left-panel [data-tile]')).toHaveCount(3);
 await page.locator('.left-panel [data-tile]').filter({hasText:'Top #2'}).click();
 await expect(page.locator('.checkout .cost strong')).toHaveText('$40');
 await page.locator('.right-panel [data-tile]').nth(1).click();
 await expect(page.locator('.checkout .cost strong')).toHaveText('$40');
});

test('tattoo payment rejection shows a clear message and permits retry',async({page})=>{
 await page.evaluate(()=>{const old=window.appearanceMock;window.rejectTattoo=true;window.appearanceMock=(event,data)=>event==='appearance_apply_tattoo'?{ok:!window.rejectTattoo,error:'funds'}:old(event,data);});
 await page.getByRole('button',{name:'TATTOOS',exact:true}).click();
 await page.getByRole('button',{name:'TORSO',exact:true}).click();
 await page.locator('.left-panel [data-tile]').first().click();
 await page.getByRole('button',{name:'APPLY · $100'}).click();
 await page.locator('[data-modal-confirm]').click();
 await expect(page.getByRole('alert')).toContainText('Not enough money for this tattoo');
 await expect(page.getByRole('dialog')).toBeVisible();
 await page.evaluate(()=>window.rejectTattoo=false);
 await page.locator('[data-modal-confirm]').click();
 await expect(page.getByRole('dialog')).toHaveCount(0);
});
