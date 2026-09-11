import { useEffect } from "react";
import { Mouse } from "lucide-react";
import { nui } from "./nui.js";
export function NativeMouseIcon({ control, label }) {
  return (
    <span
      className="native-mouse-icon"
      data-native-control={control}
      role="img"
      aria-label={label}
    >
      <Mouse />
    </span>
  );
}
export function useNativeHints(visible, entering, loading, closing, navigation) {
  useEffect(() => {
    if (!visible || !window.GetParentResourceName) return;
    let frame;
    const until = performance.now() + 750;
    const report = () => {
      const footer = document.querySelector(".help");
      if (!footer) return;
      const rect = (r) => ({
        x: r.x / window.innerWidth,
        y: r.y / window.innerHeight,
        w: r.width / window.innerWidth,
        h: r.height / window.innerHeight,
      });
      nui("appearance_instructional_layout", {
        footer: rect(footer.getBoundingClientRect()),
        closing,
        labels: [...footer.children].flatMap(row=>[...row.children].map(el=>el.textContent.replace(/↵|ESC|TAB/g," ").trim())),
        icons: [...footer.querySelectorAll("[data-native-control]")].map(
          (el) => ({
            ...rect(el.getBoundingClientRect()),
            control: Number(el.dataset.nativeControl),
          }),
        ),
      }).catch(() => {});
    };
    const tick = () => {
      report();
      if (performance.now() < until) frame = requestAnimationFrame(tick);
    };
    tick();
    window.addEventListener("resize", report);
    return () => {
      cancelAnimationFrame(frame);
      window.removeEventListener("resize", report);

    };
  }, [visible, entering, loading, closing, navigation]);
}
