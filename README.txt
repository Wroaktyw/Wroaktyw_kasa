WROAKTYW — System Voucherów i Kodów QR (v1)

ZAWARTOŚĆ PACZKI
- schema.sql            — gotowa migracja dla Supabase (tabele + funkcje RPC + RLS)
- config.js             — plik konfiguracyjny (na razie pusty = tryb testowy localStorage)
- admin-vouchery.html   — panel administratora: tworzenie ofert, automatyczne generowanie kodów QR, podgląd statusów i pobieranie PNG
- kasa.html             — strona realizacji dla partnera (kasa.wroaktyw.pl/?token=...)

JAK PRZETESTOWAĆ TERAZ (BEZ SUPABASE)
1. Rozpakuj paczkę do jednego folderu na komputerze.
2. Otwórz plik admin-vouchery.html w przeglądarce.
3. Utwórz pierwszą ofertę (np. 5 kodów, opcjonalny 4-cyfrowy PIN).
4. Kliknij przycisk "QR", aby zobaczyć wygenerowany kod QR i pobrać go jako PNG.
5. Kliknij przycisk "Kasa" obok dowolnego kodu — otworzy się kasa.html w trybie testowym.
6. Kliknij "Zrealizuj voucher" -> potwierdź -> wróć do admin-vouchery.html: status zmieni się na "Zrealizowany" z dokładną datą i godziną.

JAK PODPIĄĆ SUPABASE PO UTWORZENIU PROJEKTU
1. Wklej zawartość pliku schema.sql w Supabase -> SQL Editor -> Run.
2. Wpisz SUPABASE_URL i SUPABASE_ANON_KEY w pliku config.js.
