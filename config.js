// Konfiguracja WROAKTYW — Vouchery i Kody QR
// Dopóki SUPABASE_URL i SUPABASE_ANON_KEY są puste, obie strony
// (admin-vouchery.html i kasa.html) działają w TRYBIE TESTOWYM (localStorage).
// Dzięki temu możesz przetestować cały proces od razu, bez bazy danych.

window.WROAKTYW_CONFIG = {
  SUPABASE_URL: '',        // np. 'https://xxxx.supabase.co'
  SUPABASE_ANON_KEY: '',   // publiczny klucz anon z ustawień projektu Supabase
  BASE_REDEEM_URL: 'https://kasa.wroaktyw.pl'
};
