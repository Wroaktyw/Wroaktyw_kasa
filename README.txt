WROAKTYW — System Voucherów i Kodów QR (v5)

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
