/**
 * Forma tekshiruvidan o‘tmadi: birinchi xato maydonni ekran o‘rtasiga aylantirib, unga fokus beradi.
 * `setErrors(...)` dan keyin chaqiriladi — qidiruv keyingi kadrda, React yangi `aria-invalid` / `[data-error]` ni
 * DOM’ga yozib bo‘lgach ishlaydi (darhol qidirilsa, element hali yo‘q va sahifa joyida qoladi — mobilda foydalanuvchi
 * pastdagi tugma yonida xatoni ko‘rmay qoladi).
 */
export function focusFirstError(root?: ParentNode | null) {
  requestAnimationFrame(() => {
    const el = (root ?? document).querySelector<HTMLElement>("[aria-invalid=true], [data-error]");
    if (!el) return;
    // block: "center" — yopishqoq sarlavha yoki pastki panel ostida qolmasin; silliqlik CSS’dagi scroll-behavior’dan
    el.scrollIntoView({ block: "center" });
    el.focus({ preventScroll: true });
  });
}
