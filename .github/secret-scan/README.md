# Kontrola sekretów

W każdym nowym klonie uruchom w Git Bash na Windows x64 lub w Bash na Linux x64

```sh
bash .github/secret-scan/install.sh
```

Instalator pobiera Gitleaks 8.30.1 z oficjalnego wydania i weryfikuje SHA-256. Opcjonalnie jako argument przyjmuje lokalne archiwum tego wydania. Wspólny katalog Git przechowuje skaner, reguły i hooki dla wszystkich worktree, również na starszych gałęziach. Po zmianie reguł ponów instalację. Instalator zatrzymuje się przy obcym hooku lub własnym core.hooksPath. W takim klonie zintegruj obie kontrole przed rozpoczęciem pracy.

- Przed commitem skan obejmuje przygotowaną różnicę oraz komunikat. Przed pushem obejmuje historię każdego wysyłanego commita, w tym scalenia i usunięte później wartości. Wymaga pełnego klonu. Awaria kontroli zatrzymuje operację.
- Kontrola obejmuje też nazwy plików. Blokuje wybrane rozszerzenia archiwów, baz i kluczy nawet przy wymuszonym dodaniu. Git może pomijać zawartość binarną w różnicach. Przed publikacją przejrzyj załączniki oddzielnie.
- Wynik skanera pozostaje ukryty, ponieważ nawet nazwa pliku lub opis commita może zawierać dane. Przy blokadzie sprawdź lokalnie przygotowane zmiany i historię. Jeśli sekret mógł opuścić komputer, unieważnij go u dostawcy. Wyjątki dla sprawdzonych historycznych alarmów ogranicz do konkretnego commita, pliku, reguły i wiersza w pliku .gitleaksignore obok instalatora. Nie wyłączaj całego katalogu testów.
- Przed publikacją opisu PR lub logu przekaż jego treść na standardowe wejście poniższego polecenia. Zrzuty wykonuj na danych demonstracyjnych. Sprawdź ręcznie adresy, odnośniki, kody QR i pola formularzy. Skan tekstowy nie sprawdza pikseli i nie rozpoznaje każdego sekretu.
- Hooki są lokalne i można je ominąć. Zmiany przez przeglądarkę lub API ich nie uruchamiają. Workflow Secret scan sprawdza historię oraz tytuł i treść PR już po przekazaniu ich do GitHub. Nie umieszczaj w nich sekretów.
- W repo publicznym działa standardowy runner Linux. W prywatnym zadanie pozostaje pominięte do ustawienia zmiennej repo ENABLE_SECRET_SCAN na true w Settings → Secrets and variables → Actions → Variables. Najpierw potwierdź twardy limit wydatków. Pominięte zadanie nie potwierdza skanu. Inne workflow mają własne zasady.

```sh
scan="$(git rev-parse --git-common-dir)/hooks/secret-scan/scan.sh"
bash "$scan" text < plik-do-sprawdzenia.txt
bash "$scan" history HEAD
bash .github/secret-scan/test.sh /sciezka/do/archiwum-gitleaks
```

Wycofanie instalacji polega na usunięciu wyłącznie trzech zainstalowanych hooków pre-commit, commit-msg, pre-push i ich katalogu secret-scan ze wspólnego katalogu hooks, po sprawdzeniu, że od instalacji nie zostały zastąpione.
