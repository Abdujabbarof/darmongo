package app

import (
	"crypto/hmac"
	crand "crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"regexp"
	"strconv"
	"strings"
	"time"
)

// Claims — JWT ichidagi ma'lumot. Role: customer | super_admin | branch_staff.
type Claims struct {
	Sub      int64  `json:"sub"`
	Role     string `json:"role"`
	BranchID int64  `json:"branch_id,omitempty"`
	Exp      int64  `json:"exp"`
}

var b64 = base64.RawURLEncoding

func (a *App) signToken(c Claims) (string, error) {
	header := b64.EncodeToString([]byte(`{"alg":"HS256","typ":"JWT"}`))
	payloadJSON, err := json.Marshal(c)
	if err != nil {
		return "", err
	}
	payload := b64.EncodeToString(payloadJSON)
	mac := hmac.New(sha256.New, []byte(a.cfg.JWTSecret))
	mac.Write([]byte(header + "." + payload))
	return header + "." + payload + "." + b64.EncodeToString(mac.Sum(nil)), nil
}

func (a *App) parseToken(tok string) (*Claims, error) {
	parts := strings.Split(strings.TrimSpace(tok), ".")
	if len(parts) != 3 {
		return nil, errors.New("token formati noto'g'ri")
	}
	mac := hmac.New(sha256.New, []byte(a.cfg.JWTSecret))
	mac.Write([]byte(parts[0] + "." + parts[1]))
	got, err := b64.DecodeString(parts[2])
	if err != nil || subtle.ConstantTimeCompare(mac.Sum(nil), got) != 1 {
		return nil, errors.New("token imzosi noto'g'ri")
	}
	payload, err := b64.DecodeString(parts[1])
	if err != nil {
		return nil, errors.New("token o'qilmadi")
	}
	var c Claims
	if err := json.Unmarshal(payload, &c); err != nil {
		return nil, errors.New("token o'qilmadi")
	}
	if time.Now().Unix() > c.Exp {
		return nil, errors.New("token muddati tugagan")
	}
	return &c, nil
}

// --- parollar: PBKDF2-HMAC-SHA256 (standart kutubxona bilan) ---

const pbkdf2Iter = 120000

func pbkdf2SHA256(password, salt []byte, iter, keyLen int) []byte {
	prf := hmac.New(sha256.New, password)
	hashLen := prf.Size()
	numBlocks := (keyLen + hashLen - 1) / hashLen
	var buf [4]byte
	dk := make([]byte, 0, numBlocks*hashLen)
	u := make([]byte, hashLen)
	for block := 1; block <= numBlocks; block++ {
		prf.Reset()
		prf.Write(salt)
		buf[0] = byte(block >> 24)
		buf[1] = byte(block >> 16)
		buf[2] = byte(block >> 8)
		buf[3] = byte(block)
		prf.Write(buf[:4])
		dk = prf.Sum(dk)
		t := dk[len(dk)-hashLen:]
		copy(u, t)
		for n := 2; n <= iter; n++ {
			prf.Reset()
			prf.Write(u)
			u = u[:0]
			u = prf.Sum(u)
			for x := range u {
				t[x] ^= u[x]
			}
		}
	}
	return dk[:keyLen]
}

func hashPassword(pw string) string {
	salt := make([]byte, 16)
	_, _ = crand.Read(salt)
	dk := pbkdf2SHA256([]byte(pw), salt, pbkdf2Iter, 32)
	return fmt.Sprintf("pbkdf2$%d$%s$%s", pbkdf2Iter, base64.StdEncoding.EncodeToString(salt), base64.StdEncoding.EncodeToString(dk))
}

func checkPassword(pw, stored string) bool {
	parts := strings.Split(stored, "$")
	if len(parts) != 4 || parts[0] != "pbkdf2" {
		return false
	}
	iter, err := strconv.Atoi(parts[1])
	if err != nil || iter < 1 {
		return false
	}
	salt, err := base64.StdEncoding.DecodeString(parts[2])
	if err != nil {
		return false
	}
	want, err := base64.StdEncoding.DecodeString(parts[3])
	if err != nil {
		return false
	}
	return subtle.ConstantTimeCompare(pbkdf2SHA256([]byte(pw), salt, iter, len(want)), want) == 1
}

// --- telefon ---

var phoneRe = regexp.MustCompile(`^\+998\d{9}$`)

func normalizePhone(p string) (string, bool) {
	p = strings.NewReplacer(" ", "", "-", "", "(", "", ")", "").Replace(strings.TrimSpace(p))
	if strings.HasPrefix(p, "998") {
		p = "+" + p
	}
	if len(p) == 9 && !strings.HasPrefix(p, "+") {
		p = "+998" + p
	}
	return p, phoneRe.MatchString(p)
}

// --- mijoz: telefon + kod (DEMO: doimiy kod, SMS yuborilmaydi) ---

func (a *App) handleOTPRequest(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Phone string `json:"phone"`
	}
	if !decodeJSON(w, r, &req) {
		return
	}
	phone, ok := normalizePhone(req.Phone)
	if !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak", nil)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"sent":      true,
		"phone":     phone,
		"demo_code": a.setting(r.Context(), "demo_otp_code", "1111"),
		"note":      "DEMO: haqiqiy SMS yuborilmaydi, kod javobda ko'rsatiladi",
	})
}

func (a *App) handleOTPVerify(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Phone string `json:"phone"`
		Code  string `json:"code"`
		Name  string `json:"name"`
		Lang  string `json:"lang"`
		// S21: oferta va shaxsiy ma'lumotlar roziligi (yangi mijoz uchun majburiy), S21c: reklama roziligi (ixtiyoriy)
		AcceptTerms    *bool `json:"accept_terms"`
		MarketingOptIn *bool `json:"marketing_opt_in"`
	}
	if !decodeJSON(w, r, &req) {
		return
	}
	ctx := r.Context()
	phone, ok := normalizePhone(req.Phone)
	if !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak", nil)
		return
	}
	if strings.TrimSpace(req.Code) != a.setting(ctx, "demo_otp_code", "1111") {
		writeError(w, http.StatusUnauthorized, "otp_invalid", "Kod noto'g'ri", nil)
		return
	}
	lang := "uz"
	if strings.ToLower(req.Lang) == "ru" {
		lang = "ru"
	}
	var exists bool
	if err := a.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM customers WHERE phone = $1)`, phone).Scan(&exists); err != nil {
		serverError(w, err)
		return
	}
	if !exists && !boolv(req.AcceptTerms) { // BE-07: yangi hisob faqat rozilik bilan ochiladi
		writeError(w, http.StatusUnprocessableEntity, "terms_required", "Ommaviy oferta va shaxsiy ma'lumotlarni qayta ishlashga rozilik kerak", nil)
		return
	}
	var id int64
	var name, savedLang string
	err := a.db.QueryRow(ctx, `INSERT INTO customers(phone, name, lang) VALUES ($1, $2, $3)
		ON CONFLICT (phone) DO UPDATE SET
			name = CASE WHEN EXCLUDED.name <> '' THEN EXCLUDED.name ELSE customers.name END,
			lang = EXCLUDED.lang
		RETURNING id, name, lang`, phone, strings.TrimSpace(req.Name), lang).Scan(&id, &name, &savedLang)
	if err != nil {
		serverError(w, err)
		return
	}
	if _, err := a.db.Exec(ctx, `UPDATE customers SET
			terms_accepted_at = COALESCE(terms_accepted_at, CASE WHEN $2 THEN now() END),
			marketing_opt_in = COALESCE($3, marketing_opt_in)
		WHERE id = $1`, id, boolv(req.AcceptTerms), req.MarketingOptIn); err != nil {
		serverError(w, err)
		return
	}
	tok, err := a.signToken(Claims{Sub: id, Role: "customer", Exp: time.Now().Add(30 * 24 * time.Hour).Unix()})
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"access_token":     tok,
		"token_type":       "Bearer",
		"is_new":           !exists,
		"profile_complete": name != "",
		"customer":         map[string]any{"id": id, "phone": phone, "name": name, "lang": savedLang},
	})
}

func (a *App) handleMe(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	var phone, name, lang string
	if err := a.db.QueryRow(r.Context(), `SELECT phone, name, lang FROM customers WHERE id = $1`, c.Sub).Scan(&phone, &name, &lang); err != nil {
		notFoundOr500(w, err, "Mijoz topilmadi")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"id": c.Sub, "phone": phone, "name": name, "lang": lang})
}

// --- xodimlar: login + parol ---

func (a *App) handleStaffLogin(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Username string `json:"username"`
		Password string `json:"password"`
	}
	if !decodeJSON(w, r, &req) {
		return
	}
	ctx := r.Context()
	username := strings.TrimSpace(req.Username)
	var id int64
	var hash, fullName, role string
	var branchID *int64
	var active bool
	err := a.db.QueryRow(ctx, `SELECT id, password_hash, full_name, role, branch_id, active FROM staff_users WHERE username = $1`, username).
		Scan(&id, &hash, &fullName, &role, &branchID, &active)
	if err != nil || !active || !checkPassword(req.Password, hash) {
		writeError(w, http.StatusUnauthorized, "unauthorized", "Login yoki parol noto'g'ri", nil)
		return
	}
	var bid int64
	if branchID != nil {
		bid = *branchID
	}
	tok, err := a.signToken(Claims{Sub: id, Role: role, BranchID: bid, Exp: time.Now().Add(12 * time.Hour).Unix()})
	if err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, fmt.Sprintf("%s:%d", role, id), "login", "staff_user", id, username)
	writeJSON(w, http.StatusOK, map[string]any{
		"access_token": tok,
		"token_type":   "Bearer",
		"user":         map[string]any{"id": id, "username": username, "full_name": fullName, "role": role, "branch_id": branchID},
	})
}

func (a *App) handleStaffMe(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	var username, fullName, role string
	var branchID *int64
	if err := a.db.QueryRow(r.Context(), `SELECT username, full_name, role, branch_id FROM staff_users WHERE id = $1`, c.Sub).
		Scan(&username, &fullName, &role, &branchID); err != nil {
		notFoundOr500(w, err, "Foydalanuvchi topilmadi")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"id": c.Sub, "username": username, "full_name": fullName, "role": role, "branch_id": branchID})
}
