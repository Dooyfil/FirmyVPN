package parse

import (
	"encoding/base64"
	"strings"
	"testing"
)

const (
	vlessLink  = "vless://6f2c7e10-2f38-4da7-8e1a-3b0c9c8f9a01@92.255.107.200:443?security=reality&sni=example.com#DE-01"
	trojanLink = "trojan://pass123@test.example.com:443?security=tls#NL-02"
	ssLink     = "ss://YWVzLTI1Ni1nY206cGFzcw==@1.2.3.4:8388#FI-03"
	stubLink   = "vless://00000000-0000-0000-0000-000000000000@0.0.0.0:1?encryption=none#App%20not%20supported"
)

// Подписка в base64 из нескольких ключей должна давать все серверы.
func TestBase64SubscriptionKeepsAll(t *testing.T) {
	raw := vlessLink + "\n" + trojanLink + "\n" + ssLink
	sub := base64.StdEncoding.EncodeToString([]byte(raw))
	servers, errs := ParseInput(sub, "subscription", "https://sub", "sub")
	if len(servers) != 3 {
		t.Fatalf("ожидалось 3 сервера, получено %d (errors=%v)", len(servers), errs)
	}
}

// Заглушка «App not supported» → 0.0.0.0:1 не должна попадать в список.
func TestPlaceholderServerFiltered(t *testing.T) {
	servers, errs := ParseInput(stubLink, "subscription", "", "")
	if len(servers) != 0 {
		t.Fatalf("заглушка не отфильтрована: %+v", servers)
	}
	if len(errs) == 0 {
		t.Fatal("ожидалась ошибка о некорректном адресе")
	}
}

// Пустой Clash-шаблон не должен давать серверов.
func TestEmptyClashTemplate(t *testing.T) {
	text := "proxies: []\nproxy-groups:\n  - name: proxy\n    type: select\n    proxies: []\nrules:\n  - MATCH,DIRECT\n"
	servers, errs := ParseInput(text, "subscription", "", "")
	if len(servers) != 0 {
		t.Fatalf("ожидалось 0 серверов, получено %d", len(servers))
	}
	if len(errs) == 0 || !strings.Contains(errs[0], "прокси") {
		t.Fatalf("ожидалось сообщение о пустом Clash-конфиге, получено %v", errs)
	}
}

// Дедупликация не должна склеивать разные серверы при пустом URI.
func TestDedupeKeyFallsBackToAddress(t *testing.T) {
	a, _ := ParseLink(vlessLink)
	b, _ := ParseLink(trojanLink)
	if a == nil || b == nil {
		t.Fatal("ссылки не разобрались")
	}
	a.URI, b.URI = "", ""
	if dedupeKey(a) == dedupeKey(b) {
		t.Fatal("разные серверы получили одинаковый ключ дедупликации")
	}
}

// JSON-массив outbound'ов.
func TestJSONArray(t *testing.T) {
	text := `[{"type":"vless","server":"1.2.3.4","server_port":443,"uuid":"u1"},{"type":"dns","tag":"dns"},{"type":"trojan","server":"5.6.7.8","server_port":8443,"password":"p"}]`
	servers, _ := ParseInput(text, "manual", "", "")
	if len(servers) != 2 {
		t.Fatalf("ожидалось 2 сервера из массива, получено %d", len(servers))
	}
}
