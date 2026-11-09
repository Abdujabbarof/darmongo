package app

import (
	"embed"
	"net/http"
)

//go:embed docs/openapi.yaml docs/swagger.html
var docsFS embed.FS

func (a *App) handleOpenAPI(w http.ResponseWriter, r *http.Request) {
	b, err := docsFS.ReadFile("docs/openapi.yaml")
	if err != nil {
		serverError(w, err)
		return
	}
	w.Header().Set("Content-Type", "application/yaml; charset=utf-8")
	_, _ = w.Write(b)
}

func (a *App) handleSwaggerUI(w http.ResponseWriter, r *http.Request) {
	b, err := docsFS.ReadFile("docs/swagger.html")
	if err != nil {
		serverError(w, err)
		return
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	_, _ = w.Write(b)
}
