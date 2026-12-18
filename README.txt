WROAKTYW — System Voucherów i Kodów QR (v19)

ZAWARTOŚĆ PACZKI
- schema.sql            — gotowa migracja dla Supabase (tabele + funkcje RPC + RLS)
- config.js             — plik konfiguracyjny (na razie pusty = tryb testowy localStorage)
- admin-vouchery.html   — panel administratora: tworzenie ofert, automatyczne generowanie kodów QR, podgląd statusów i pobieranie PNG
- kasa.html             — strona realizacji dla partnera (kasa.wroaktyw.pl/?token=...)

JAK PRZETESTOWAĆ TERAZ (BEZ SUPABASE)
1. Rozpakuj paczkę do jednego folderu na komputerze.
2. Otwórz plik admin-vouchery.html w przeglądarce.
3. Utwórz pierwszą ofertę (np. 5 kodów).
4. Kliknij przycisk "QR", aby zobaczyć wygenerowany kod QR i pobrać go jako PNG.
5. Kliknij przycisk "Kasa" obok dowolnego kodu — otworzy się kasa.html w trybie testowym.
6. Kliknij "Zrealizuj voucher" -> potwierdź -> wróć do admin-vouchery.html: status zmieni się na "Zrealizowany" z dokładną datą i godziną.

JAK PODPIĄĆ SUPABASE PO UTWORZENIU PROJEKTU
1. Wklej zawartość pliku schema.sql w Supabase -> SQL Editor -> Run.
2. Wpisz SUPABASE_URL i SUPABASE_ANON_KEY w pliku config.js.

NOWOŚĆ W v4
- Dodano pole „Przypisanie vouchera” w admin-vouchery.html: Główny katalog korzyści, Liga miesięczna (z wyborem miesiąca RRRR-MM), Liga złota, Liga srebrna, Liga brązowa.
- Przypisanie jest widoczne jako kolorowa pigułka przy każdej ofercie i działa również w wyszukiwarce.
- Zaktualizowano schema.sql o kolumny assignment_type oraz league_month w tabeli voucher_offers.

NOWOŚĆ W v5
- Całkowicie usunięto kod PIN partnera z panelu admina (admin-vouchery.html), strony realizacji (kasa.html) oraz schematu bazy (schema.sql). Realizacja vouchera odbywa się jednym kliknięciem z potwierdzeniem.

NOWOŚĆ W v6
- Uproszczono wybór przeznaczenia vouchera w admin-vouchery.html zgodnie z dokumentacją WROAKTYW v1.8:
  * Główny katalog korzyści (za WRONY z Salda)
  * Nagroda — Liga Złota / Liga Srebrna / Liga Brązowa
- Dla każdej wybranej ligi pojawiają się pola: Okres / edycja ligi (np. 2026-12 lub Styczeń–Luty) oraz Data zakończenia edycji ligi (pozwala ustawić finał miesięczny albo np. 2-miesięczny).
- Zaktualizowano schema.sql o kolumny league_period i league_end_date w tabeli voucher_offers.

NOWOŚĆ W v7
- Ustawiono font-size: 16px dla wszystkich pól formularza (input, select, textarea) oraz wyszukiwarki w admin-vouchery.html, co blokuje automatyczne przybliżanie ekranu (auto-zoom) w Safari na iPhonie podczas wpisywania danych.
- Dodano zabezpieczenie przed poziomym przewijaniem kontenera na wąskich ekranach telefonów.

NOWOŚĆ W v8
- Przywrócono oryginalne rozmiary czcionek i marginesów z v6 (usunięto font-size: 16px oraz zmieniony padding kontenera).
- Dodano maximum-scale=1, user-scalable=no w tagu viewport w admin-vouchery.html, aby Safari na iPhonie nie powiększało strony przy wpisywaniu.

NOWOŚĆ W v9
- Ujednolicono czcionki, rozmiary (13px etykiety, 15px pola) oraz wygląd select/input/date w panelu admina (usunięto systemowe różnice iOS Safari przez spójne appearance: none).
- Zastąpiono pole tekstowe okresu ligi dwoma kalendarzami: Początek edycji ligi i Koniec edycji ligi.
- System automatycznie rozpoznaje i opisuje zakres: np. 1.–31. jako „Cały miesiąc: Grudzień 2026”, a 1. grudnia – 31. stycznia jako „2 mies.: Grudzień 2026–Styczeń 2027”.

NOWOŚĆ W v10
- Dodano plik index.html (kopia kasa.html), dzięki czemu główny adres https://wroaktyw.github.io/Wroaktyw_kasa/ (oraz przyszła domena kasa.wroaktyw.pl/?token=...) nie zwraca już błędu 404.
- Dodano usuwanie pojedynczej oferty z jej kodami QR (przycisk „Usuń”).
- Dodano przycisk „Druk A4” generujący gotowy arkusz z kodami QR do wydruku (3 kolumny na stronie A4, tylko aktywne/niewykorzystane kody).
- Zaktualizowano schema.sql o funkcje RPC: create_offer_with_batch oraz delete_offer (nadal bez PIN-u).

NOWOŚĆ W v11
- Usunięto przycisk „+5 kodów” oraz powiązaną z nim obsługę z panelu administratora (admin-vouchery.html).

NOWOŚĆ W v12
- Dodano przycisk „Usuń” przy każdym pojedynczym kodzie QR (tokenie) w tabeli oferty — można teraz usunąć pojedynczy kod bez usuwania całej oferty.
- Zaktualizowano schema.sql o funkcję RPC delete_voucher.

NOWOŚĆ W v13
- Wpisano produkcyjne dane Supabase do config.js:
  * SUPABASE_URL: https://bgyfwbqkunpemkpplcjc.supabase.co
  * SUPABASE_ANON_KEY: (Publishable key)
- Dodano bibliotekę @supabase/supabase-js@2 do admin-vouchery.html, kasa.html oraz index.html.

NOWOŚĆ W v14
- kasa.html oraz index.html zostały w pełni podłączone pod prawdziwe funkcje RPC w Supabase (get_voucher_by_token oraz redeem_voucher).
- Skanowanie kodu QR działa teraz na żywo na dowolnym telefonie partnera i od razu zmienia status w bazie danych.

NOWOŚĆ W v15
- admin-vouchery.html został w pełni przełączony na Supabase:
  * Odczyt z tabel partners, voucher_offers i vouchers
  * Tworzenie ofert z pulą kodów przez RPC create_offer_with_batch
  * Usuwanie oferty przez RPC delete_offer oraz pojedynczego kodu przez RPC delete_voucher
- Przycisk „Wyczyść demo” w trybie Supabase zmienia się na „Odśwież”.
- Naprawiono linkowanie QR (korzysta teraz z cfg.REDEEM_BASE_URL).

NOWOŚĆ W v16
- Dodano wbudowaną ikonę strony (favicon SVG + apple-touch-icon + theme-color) do admin-vouchery.html, kasa.html oraz index.html.
- Zakładki w przeglądarce oraz skróty na ekranie głównym telefonu mają teraz ikonę WROAKTYW zamiast domyślnego globusa.

NOWOŚĆ W v17
- Dodano osobny plik favicon.svg w repozytorium (lepsza kompatybilność z paskiem ulubionych w przeglądarkach niż data URI).
- Usunięto przestarzały napis o „trybie testowym” i pamięci przeglądarki pod przyciskiem w admin-vouchery.html.

NOWOŚĆ W v18
- Zastąpiono uproszczoną literę „W” oryginalnym sygnetem WROAKTYW (01_WROAKTYW_Logo_znak.svg) osadzonym na białym, zaokrąglonym tle jako favicon.svg.
- Zaktualizowano linki do ikony w admin-vouchery.html, kasa.html oraz index.html (?v=18, aby wymusić odświeżenie cache przeglądarki).

NOWOŚĆ W v19
- Podmieniono favicon.svg na oryginalny plik 01_WROAKTYW_Logo_znak.svg z całkowicie przezroczystym tłem (usunięto biały kwadrat z v18).
- Zaktualizowano linki do ikony w admin-vouchery.html, kasa.html oraz index.html na ?v=19, aby przeglądarka wymusiła odświeżenie cache.
