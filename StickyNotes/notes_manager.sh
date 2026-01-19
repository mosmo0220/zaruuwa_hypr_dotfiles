#!/bin/bash

NOTES_DIR="$HOME/Notes"
SYMLINK="$NOTES_DIR/active.md"

mkdir -p "$NOTES_DIR"

get_active_file() {
    if [ -L "$SYMLINK" ]; then
        basename "$(readlink -f "$SYMLINK")"
    else
        echo "Brak (nie ustawiono)"
    fi
}

while true; do
    clear
    ACTIVE=$(get_active_file)
    
    # Nagłówek TUI (Gum)
    gum style \
        --border normal --margin "1" --padding "1" --border-foreground 212 \
        "ZARZĄDZANIE NOTATKAMI" \
        "Folder: $NOTES_DIR" \
        "Aktywny plik: $ACTIVE"

    # Menu wyboru
    CHOICE=$(gum choose "Wybierz aktywny plik" "Utwórz nowy plik" "Usuń plik" "Wyjście")

    case $CHOICE in
        "Wybierz aktywny plik")
            # Pobierz listę plików .md
            FILES=$(ls "$NOTES_DIR"/*.md 2>/dev/null | xargs -n 1 basename)
            
            if [ -z "$FILES" ]; then
                gum style --foreground 196 "Brak plików .md w folderze!"
                sleep 2
                continue
            fi

            # Wybór pliku
            TARGET=$(echo "$FILES" | gum filter --placeholder "Wyszukaj notatkę...")
            
            if [ -n "$TARGET" ]; then
                # Tworzenie symlinku (nadpisanie istniejącego)
                ln -sf "$NOTES_DIR/$TARGET" "$SYMLINK"
                gum style --foreground 46 "Sukces! Aktywna notatka to teraz: $TARGET"
                sleep 1
            fi
            ;;

        "Utwórz nowy plik")
            NEW_NAME=$(gum input --placeholder "Nazwa nowej notatki (bez .md)")
            
            if [ -n "$NEW_NAME" ]; then
                FULL_PATH="$NOTES_DIR/$NEW_NAME.md"
                # Tworzenie pliku z nagłówkiem
                echo "# $NEW_NAME" > "$FULL_PATH"
                
                # Pytanie czy ustawić jako aktywny
                if gum confirm "Czy ustawić $NEW_NAME.md jako aktywny?"; then
                    ln -sf "$FULL_PATH" "$SYMLINK"
                fi
                
                gum style --foreground 46 "Utworzono $NEW_NAME.md"
                sleep 1
            fi
            ;;

        "Usuń plik")
            FILES=$(ls "$NOTES_DIR"/*.md 2>/dev/null | xargs -n 1 basename)
            
            if [ -z "$FILES" ]; then
                gum style --foreground 196 "Brak plików do usunięcia!"
                sleep 2
                continue
            fi

            TO_DELETE=$(echo "$FILES" | gum filter --placeholder "Wybierz plik do usunięcia...")
            
            if [ -n "$TO_DELETE" ]; then
                if gum confirm "Jesteś pewien, że chcesz usunąć $TO_DELETE? Tego nie da się cofnąć."; then
                    rm "$NOTES_DIR/$TO_DELETE"
                    
                    # Jeśli usunięto aktywny plik, usuń też symlink
                    if [ "$TO_DELETE" == "$ACTIVE" ]; then
                        rm "$SYMLINK"
                        gum style --foreground 220 "Usunięto aktywny plik. Pamiętaj wybrać nowy!"
                    else
                        gum style --foreground 46 "Usunięto $TO_DELETE"
                    fi
                    sleep 2
                fi
            fi
            ;;

        "Wyjście")
            clear
            exit 0
            ;;
    esac
done