package app

import (
	"encoding/json"
	"fmt"
	"math"
)

type point struct {
	Lat float64 `json:"lat"`
	Lng float64 `json:"lng"`
}

// haversineKm — ikki nuqta orasidagi to'g'ri chiziq masofasi (km).
func haversineKm(a, b point) float64 {
	const r = 6371.0
	dLat := (b.Lat - a.Lat) * math.Pi / 180
	dLng := (b.Lng - a.Lng) * math.Pi / 180
	lat1 := a.Lat * math.Pi / 180
	lat2 := b.Lat * math.Pi / 180
	h := math.Sin(dLat/2)*math.Sin(dLat/2) + math.Cos(lat1)*math.Cos(lat2)*math.Sin(dLng/2)*math.Sin(dLng/2)
	return 2 * r * math.Asin(math.Min(1, math.Sqrt(h)))
}

func lerp(a, b point, t float64) point {
	return point{Lat: a.Lat + (b.Lat-a.Lat)*t, Lng: a.Lng + (b.Lng-a.Lng)*t}
}

func pointInPolygon(p point, poly []point) bool {
	inside := false
	n := len(poly)
	j := n - 1
	for i := 0; i < n; i++ {
		pi, pj := poly[i], poly[j]
		if (pi.Lat > p.Lat) != (pj.Lat > p.Lat) &&
			p.Lng < (pj.Lng-pi.Lng)*(p.Lat-pi.Lat)/(pj.Lat-pi.Lat)+pi.Lng {
			inside = !inside
		}
		j = i
	}
	return inside
}

// inZone — yetkazish hududi (Toshkent shahrining TAXMINIY konturi, DEMO).
func (a *App) inZone(p point) bool {
	return len(a.zone) < 3 || pointInPolygon(p, a.zone)
}

func loadZone() ([]point, error) {
	raw, err := seedFS.ReadFile("seeddata/seed.json")
	if err != nil {
		return nil, err
	}
	var s struct {
		Zone [][2]float64 `json:"zone"`
	}
	if err := json.Unmarshal(raw, &s); err != nil {
		return nil, fmt.Errorf("zone: %w", err)
	}
	out := make([]point, 0, len(s.Zone))
	for _, z := range s.Zone {
		out = append(out, point{Lat: z[0], Lng: z[1]})
	}
	return out, nil
}

func round1(v float64) float64 { return math.Round(v*10) / 10 }
