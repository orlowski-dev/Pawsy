#import "@preview/pelermaid:0.2.0": mermaid
#import "template.typ": source, template

#show: template.with(
  title: "Opis projektu aplikacji internetowej sklepu zoologicznego Pawsy",
)


#pagebreak()

= Wstęp

#figure(
  image("images/pawsy-cover.png"),
  outlined: false,
)

Pawsy to aplikacja internetowa pełniąca funkcję sklepu zoologicznego, przeznaczona dla opiekunów zwierząt domowych.

== Geneza i cel projektu

Motywacją do realizacji projektu było zainteresowanie tematyką opieki nad zwierzętami oraz chęć stworzenia aplikacji ułatwiającej zakup karm i akcesoriów zoologicznych. Szczególną uwagę poświęcono możliwości szybkiego odnajdywania produktów, zapisywania ich na liście ulubionych oraz kompletowania zamówień.

Celem projektu było zaprojektowanie i wykonanie aplikacji internetowej realizującej podstawowe funkcje sklepu internetowego, obejmujące prezentację asortymentu, obsługę koszyka, rejestrację i uwierzytelnianie użytkowników, składanie zamówień oraz zarządzanie ofertą sklepu.

== Charakterystyka i zakres projektu

Aplikacja składa się z dwóch głównych części: ogólnodostępnej części sklepu oraz panelu administracyjnego. Część sklepowa umożliwia przeglądanie, filtrowanie i~sortowanie produktów, zarządzanie listą ulubionych oraz koszykiem. Zarejestrowani~i zalogowani użytkownicy mogą dodatkowo składać zamówienia oraz wyświetlać swój profil.

Panel administracyjny umożliwia zarządzanie produktami, kategoriami i~podkategoriami. Dostęp do niego ograniczony jest do użytkowników posiadających rolę administratora.

#pagebreak()

== Wykorzystane technologie

Aplikację wykonano w architekturze MVC (Model-View-Controller), wykorzystując następujące technologie i narzędzia:

- *.NET 10 i C\#* - środowisko wykonawcze i język programowania;
- *.NET Core MVC* - obsługa żądań HTTP i logiki aplikacji;
- *ASP.NET Core Identity* - uwierzytelnianie i autoryzacja użytkowników;
- *Entity Framework Core* - mapowanie obiektowo-relacyjne i migracje bazy danych;
- *SQLite* - przechowywanie danych aplikacji;
- *Razor* - dynamiczne generowanie widoków HTML;
- *JavaScript i jQuery* - obsługa interakcji po stronie klienta;
- *Web Storage API* - przechowywanie koszyka, ulubionych i podglądu zamówienia w przeglądarce;
- *Figma* - projektowanie prototypów interfejsu użytkownika.

Zastosowanie architektury MVC umożliwiło rozdzielenie modelu danych, logiki obsługi żądań oraz warstwy prezentacji. Dane produktów, kont użytkowników i~zamówień przechowywane są w relacyjnej bazie danych, natomiast koszyk i lista ulubionych wykorzystują pamięć lokalną przeglądarki.

= Scenariusz aplikacji

Scenariusz korzystania z aplikacji Pawsy obejmuje proces zakupowy od przeglądania asortymentu do złożenia zamówienia. Zakres dostępnych funkcjonalności zależy od stanu uwierzytelnienia użytkownika.

== Scenariusz użytkownika niezalogowanego (gościa)

Użytkownik odwiedza stronę główną sklepu, zapoznaje się z ofertą oraz przechodzi do katalogu produktów. Może filtrować i sortować produkty, wyświetlać ich szczegóły, dodawać je do listy ulubionych oraz kompletować koszyk. Zawartość koszyka i listy ulubionych przechowywana jest lokalnie w przeglądarce, dzięki czemu pozostaje dostępna po ponownym otwarciu strony.

Gość może przejść do formularza zamówienia, jednak jego złożenie wymaga uwierzytelnienia. W tym celu użytkownik może utworzyć konto lub zalogować się na istniejące.

== Scenariusz użytkownika zalogowanego (klienta)

Po zalogowaniu użytkownik zachowuje dostęp do wszystkich funkcji dostępnych dla gościa, a dodatkowo uzyskuje możliwość wyświetlenia swojego profilu oraz składania zamówień.

Klient kompletuje koszyk, określa liczbę sztuk poszczególnych produktów, a~następnie przechodzi do formularza zamówienia. Uzupełnia dane kontaktowe, wybiera metodę dostawy i płatności oraz sprawdza podsumowanie kosztów.
Po~zatwierdzeniu formularza aplikacja weryfikuje przesłane pozycje, pobiera aktualne ceny produktów i zapisuje zamówienie wraz z jego pozycjami w bazie danych. Po~pomyślnym zapisie koszyk zostaje opróżniony, a użytkownikowi wyświetlane jest potwierdzenie złożenia zamówienia wraz z możliwością przejścia do jego szczegółów.

Użytkownik może w dowolnym momencie wylogować się z aplikacji.

= Role użytkowników

W aplikacji Pawsy wyróżniono trzy typy użytkowników: gościa, zalogowanego klienta oraz administratora. Zakres dostępnych funkcjonalności zależy od stanu uwierzytelnienia oraz posiadanych uprawnień. Obsługa uwierzytelniania i autoryzacji realizowana jest za pomocą ASP.NET Core Identity. Zestawienie uprawnień poszczególnych roli przestawiono w tabeli @zestawienie-uprawnien-userow.

== Gość

Użytkownik nieuwierzytelniony, posiadający dostęp do publicznej części sklepu. Może przeglądać, filtrować i sortować produkty, wyświetlać ich szczegóły, zarządzać listą ulubionych oraz koszykiem. Może również otworzyć formularz zamówienia, jednak jego złożenie wymaga zalogowania. Gość ma możliwość rejestracji konta oraz logowania.

== Klient

Użytkownik uwierzytelniony, posiadający dostęp do wszystkich funkcjonalności zakupowych sklepu. Oprócz operacji dostępnych dla gościa może składać zamówienia, wyświetlać potwierdzenie i szczegóły ostatniego zamówienia w bieżącej sesji przeglądarki, przeglądać swój profil oraz wylogować się z aplikacji.

== Administrator

Użytkownik uwierzytelniony, posiadający przypisaną rolę Admin. Oprócz funkcjonalności klienta ma dostęp do wydzielonego panelu administracyjnego, umożliwiającego przeglądanie, dodawanie, edytowanie i usuwanie produktów, kategorii oraz podkategorii.

#pagebreak()


#figure(
  table(
    columns: (3fr, 1fr, 1fr, 1fr),
    inset: 8pt,
    stroke: 0.3pt,
    align: (left, center, center, center),
    table.header(
      table.cell(align: center)[*Funkcjonalność*],
      table.cell(align: center)[*Gość*],
      table.cell(align: center)[*Klient*],
      table.cell(align: center)[*Administrator*],
    ),
    [Przeglądanie katalogu], [+], [+], [+],
    [Filtrowanie i sortowanie produktów], [+], [+], [+],
    [Wyświetlanie szczegółów produktu], [+], [+], [+],
    [Zarządzanie listą ulubionych], [+], [+], [+],
    [Zarządzanie koszykiem], [+], [+], [+],
    [Dostęp do formularza zamówienia], [+], [+], [+],
    [Rejestracja i logowanie], [+], [-], [-],
    [Składanie zamówień], [-], [+], [+],
    [Dostęp do profilu], [-], [+], [+],
    [Wylogowanie], [-], [+], [+],
    [Dostęp do panelu administracyjnego], [-], [-], [+],
    [Zarządzanie produktami], [-], [-], [+],
    [Zarządzanie kategoriami], [-], [-], [+],
    [Zarządzanie podkategoriami], [-], [-], [+],
  ),
  caption: "Zestawienie uprawnień użytkowników",
) <zestawienie-uprawnien-userow>

Gość i klient stanowią logiczne typy użytkowników wynikające ze stanu uwierzytelnienia, natomiast administrator jest identyfikowany na podstawie przypisanej roli Admin. Dostęp do obszaru administracyjnego jest zabezpieczony mechanizmem autoryzacji po stronie serwera.

= Diagramy przypadków użycia

== Katalog produktów i lista ulubionych

Odwiedzający może przeglądać katalog produktów, wybierać kategorie, filtrować asortyment według podkategorii i maksymalnej ceny oraz sortować produkty według nazwy lub ceny. Dostępne jest również wyświetlanie szczegółów produktu oraz udostępnianie jego adresu.

Lista ulubionych umożliwia zapisywanie i usuwanie produktów oraz wyczyszczenie całej listy. Dane przechowywane są w localStorage, dlatego korzystanie z tej funkcjonalności nie wymaga uwierzytelnienia.

#figure(
  mermaid(read("diagramy/uc-katalog-ulubione.mmd")),
  kind: image,
  caption: "Diagram przypadków użycia katalogu produktów i listy ulubionych",
)

#pagebreak()

== Koszyk i formularz zamówienia

Odwiedzający może dodawać produkty do koszyka, zmieniać ich ilość, usuwać poszczególne pozycje oraz opróżniać cały koszyk. Zawartość koszyka przechowywana jest w pamięci lokalnej przeglądarki.

Formularz zamówienia umożliwia wprowadzenie danych kontaktowych, wybór dostawy kurierskiej lub odbioru osobistego, wprowadzenie dodatkowych uwag oraz sprawdzenie całkowitego kosztu zamówienia. Jedyną dostępną metodą płatności jest płatność przy odbiorze. Przed przesłaniem formularza użytkownik musi potwierdzić poprawność wprowadzonych danych.

#figure(
  mermaid(read("diagramy/uc-koszyk-zamowienie.mmd")),
  kind: image,
  caption: "Diagram przypadków użycia koszyka i formularza zamówienia",
)

#pagebreak()

== Składanie i podgląd zamówienia

Złożenie zamówienia wymaga uwierzytelnienia użytkownika. Proces obejmuje weryfikację zawartości koszyka, pobranie aktualnych cen produktów z bazy danych oraz zapis zamówienia wraz z jego pozycjami.

Po pomyślnym wykonaniu operacji aplikacja opróżnia koszyk i wyświetla potwierdzenie zamówienia. Potwierdzenie oraz szczegóły ostatniego zamówienia wykorzystują dane zapisane w sessionStorage.

#figure(
  mermaid(read("diagramy/uc-skladanie-zamowienia.mmd")),
  kind: image,
  caption: "Diagram przypadków użycia składania zamówienia",
)

#pagebreak()

== Uwierzytelnianie i obsługa konta

Gość może utworzyć konto lub zalogować się przy użyciu nazwy użytkownika i hasła. Pomyślna rejestracja powoduje automatyczne zalogowanie użytkownika.

Uwierzytelniony użytkownik może wyświetlić swój profil, zawierający identyfikator konta, imię i nazwisko, nazwę użytkownika oraz adres e-mail. Dostępna jest również funkcja wylogowania.

#figure(
  mermaid(read("diagramy/uc-uwierzytelnienie.mmd")),
  kind: image,
  caption: "Diagram przypadków użycia uwierzytelniania i obsługi konta",
)

#pagebreak()

== Panel administracyjny

Administrator posiada dostęp do wydzielonego obszaru aplikacji, umożliwiającego zarządzanie asortymentem sklepu. Funkcjonalności administracyjne obejmują wyświetlanie pulpitu oraz zarządzanie produktami, kategoriami i podkategoriami.

Dla każdej z wymienionych grup danych dostępne są operacje CRUD, obejmujące wyświetlanie listy rekordów i ich szczegółów, dodawanie, edycję oraz usuwanie.

Dostęp do panelu administracyjnego wymaga przypisania użytkownikowi roli Admin.

#figure(
  mermaid(read("diagramy/uc-panel-admina.mmd")),
  kind: image,
  caption: "Diagram przypadków użycia panelu administracyjnego",
)

#pagebreak()

= Uproszczony diagram ERD

Diagram ERD przedstawia najważniejsze encje występujące w aplikacji Pawsy oraz powiązania pomiędzy nimi. Uwzględnia obiekty związane z katalogiem produktów, kontami użytkowników oraz zdarzeniem biznesowym, jakim jest złożenie zamówienia.

#figure(
  mermaid(read("diagramy/dc-erd.mmd")),
  kind: image,
  caption: "Uproszczony diagram ERD z powiązaniami obiektów i zdarzeń",
)

== Powiązania obiektów i zdarzeń

Podstawowym zdarzeniem biznesowym w aplikacji jest złożenie zamówienia przez uwierzytelnionego użytkownika. W wyniku tego zdarzenia powstaje obiekt Order oraz powiązane z nim obiekty OrderItem. Każda pozycja przechowuje nazwę produktu, jego cenę jednostkową ustaloną podczas składania zamówienia oraz zamówioną ilość.

Powiązanie użytkownika z zamówieniem realizowane jest poprzez właściwość UserId, bez zdefiniowanego klucza obcego do tabeli AspNetUsers. Pozycje zamówienia nie przechowują identyfikatora produktu, lecz kopię jego nazwy i ceny. Dzięki temu późniejsza modyfikacja lub usunięcie produktu nie zmienia zapisanych danych zamówienia.

#pagebreak()

= Model danych i walidacja

Model danych aplikacji Pawsy został zaimplementowany w języku C\# z~wykorzystaniem Entity Framework Core. Klasy modelu reprezentują produkty, kategorie, podkategorie, użytkowników oraz zamówienia wraz z ich pozycjami.

Dostęp do bazy danych realizowany jest za pośrednictwem klasy `ApplicationDbContext`, dziedziczącej po `IdentityDbContext<AppUser>`. Takie~rozwiązanie umożliwia przechowywanie danych sklepu oraz danych mechanizmu ASP.NET Core Identity w jednej bazie SQLite.

== Model katalogu produktów

Katalog produktów składa się z trzech podstawowych klas: `Product`, `ProductCategory` oraz `ProductSubcategory`. Każdy produkt przypisany jest do kategorii i podkategorii, natomiast każda podkategoria posiada odwołanie do kategorii nadrzędnej.

Klasa `Product` zawiera nazwę, opis, cenę regularną, opcjonalną cenę promocyjną oraz kolekcję ścieżek do zdjęć. Właściwość obliczeniowa `OnSale` określa, czy produkt objęty jest promocją. Nie jest ona zapisywana w bazie danych ze względu na zastosowanie atrybutu `[NotMapped]`.

#figure(
  mermaid(read("diagramy/cd-model-katalogu-produktow.mmd"), height: 48%),
  kind: image,
  caption: "Diagram klas modelu katalogu produktów",
)

Podczas dodawania lub edytowania produktu administrator wybiera podkategorię, natomiast kategorię główną aplikacja ustala automatycznie na podstawie jej powiązania z podkategorią.

== Model zamówień

Model zamówień składa się z klas `Order` oraz `OrderItem`. Klasa~`Order` przechowuje identyfikator zamówienia, identyfikator użytkownika, datę utworzenia oraz kolekcję pozycji.

Każda pozycja zamówienia zawiera nazwę produktu, cenę jednostkową obowiązującą podczas składania zamówienia oraz liczbę zamówionych sztuk. Pozycja nie zawiera identyfikatora produktu, dzięki czemu późniejsze zmiany w katalogu nie wpływają na zapisane dane zamówienia.

Do przesyłania danych pomiędzy przeglądarką a serwerem wykorzystywane są klasy `CreateOrderRequest` oraz `CreateOrderItemRequest`.

#figure(
  mermaid(read("diagramy/cd-zamowien-i-zadan.mmd")),
  kind: image,
  caption: "Diagram klas zamówień oraz modeli żądania",
)

Dane kontaktowe, adres dostawy, sposób dostawy, metoda płatności oraz dodatkowe uwagi nie są elementami encji `Order`. Informacje te przechowywane są wyłącznie w~lokalnym podglądzie zamówienia w `sessionStorage`.

Powiązanie `Order.UserId` z użytkownikiem ma charakter logiczny. W bazie danych nie zdefiniowano dla tej właściwości klucza obcego do tabeli użytkowników.

== Model użytkownika

Klasa `AppUser` rozszerza klasę `IdentityUser` dostarczaną przez ASP.NET Core Identity o właściwość `FullName`, przechowującą imię i nazwisko użytkownika.

Mechanizm Identity odpowiada za przechowywanie danych konta, haszowanie haseł, uwierzytelnianie oraz przypisywanie użytkowników do ról. Do prezentacji danych zalogowanego użytkownika wykorzystywany jest model `UserProfileViewModel`.

#figure(
  mermaid(read("diagramy/cd-uzytkownicy-i-role.mmd"), width: 48%),
  kind: image,
  caption: "Uproszczony diagram klas użytkownika i ról",
)

#pagebreak()

== Modele widoków

W aplikacji wykorzystano dodatkowe modele przeznaczone do przekazywania danych pomiędzy kontrolerami i widokami. Pozwalają one ograniczyć zakres danych udostępnianych formularzom oraz oddzielić sposób prezentacji informacji od struktury encji.

#figure(
  mermaid(read("diagramy/cd-modele-widokow.mmd"), height: 66%),
  kind: image,
  caption: "Diagram wybranych modeli widoków",
)

== Walidacja danych

Walidacja danych w aplikacji realizowana jest na kilku poziomach: w formularzach HTML, skryptach JavaScript, kontrolerach ASP.NET Core MVC, mechanizmie Identity oraz poprzez ograniczenia relacyjnej bazy danych.

Walidacja formularza produktu wykorzystuje atrybuty `[Required]` oraz `[Range]` z~przestrzeni nazw `System.ComponentModel.DataAnnotations`.

#figure(
  ```cs
  [Required]
  public string Name { get; set; } = string.Empty;

  [Range(typeof(decimal), "0.01", "999999999",
      ParseLimitsInInvariantCulture = true)]
  public decimal Price { get; set; }

  [Range(typeof(decimal), "0.01", "999999999",
      ParseLimitsInInvariantCulture = true)]
  public decimal? SalePrice { get; set; }

  [Required]
  public Guid? SubcategoryId { get; set; }
  ```,
  caption: "Fragment kodu walidacji formularza produktu",
)

Dodatkowe reguły biznesowe sprawdzane są w metodach kontrolerów administracyjnych. Przykładem jest sprawdzenie zależności pomiędzy ceną regularną i promocyjną, a unikatowość nazw produktów i kategorii zapewniają dodatkowo indeksy unikatowe w bazie danych.

#figure(
  ```cs
  if (model.SalePrice >= model.Price)
      ModelState.AddModelError(
          nameof(model.SalePrice),
          "Cena promocyjna musi być niższa od zwykłej."
      );
  ```,
  caption: "Sprawdzenie zależności pomiędzy ceną regularną i promocyjną",
)

Kontroler `AccountController` sprawdza, czy wymagane pola nie są puste. Podczas tworzenia konta dodatkową walidację nazwy użytkownika, adresu e-mail i hasła wykonuje ASP.NET Core Identity.

#pagebreak()

= Migracja i inicjalizacja bazy danych

Do zarządzania strukturą relacyjnej bazy danych wykorzystano mechanizm migracji Entity Framework Core w podejściu Code First. Struktura bazy danych wynika z klas modelu, ich właściwości, atrybutów oraz powiązań pomiędzy encjami.

Aplikacja wykorzystuje bazę SQLite zapisywaną w pliku app.db. Konfiguracja połączenia znajduje się w pliku `appsettings.json`.

#figure(
  ```json
  "DefaultConnection": "DataSource=app.db;Cache=Shared"
  ```,
  caption: "Konfiguracja połączenia z bazą danych",
)

== Historia migracji

Migracje przechowywane są w katalogu `Data/Migrations`.

#figure(
  table(
    columns: (1fr, 2fr),
    inset: 8pt,
    stroke: 0.3pt,
    table.header(
      table.cell(align: center)[*Nazwa migracji*],
      table.cell(align: center)[*Zakres zmian*],
    ),
    [ProductCategory], [Utworzenie tabeli kategorii],
    [Product], [Utworzenie tabeli produktów],
    [ProductSubcategory], [Utworzenie tabeli podkategorii],
    [ProductAddSubcategory], [Dodanie powiązania produktu z podkategorią],
    [CustomAppUser], [Utworzenie tabel Identity z rozszerzonym modelem użytkownika],
    [AddProductImages], [Dodanie kolekcji zdjęć produktu],
    [FixAppUserSnapshot], [Synchronizacja historii modelu bez zmiany struktury bazy],
    [AddOrders], [Utworzenie tabel zamówień i ich pozycji],
    [AddRoles], [Migracja bez operacji zmieniających strukturę bazy],
  ),
  caption: "Wykaz utworzonych migracji",
)

== Tworzenie i aktualizacja bazy danych

Migracje wykonywane są za pomocą narzędzia `dotnet ef`. Poniższe polecenia umożliwiają sprawdzenie dostępnych migracji, aktualizację bazy oraz wygenerowanie kolejnej migracji podczas rozbudowy modelu.

Polecenia muszą zostać wykonane w katalogu `Pawsy` lub należy do każdego polecenia dodać sufiks `--project Pawsy`, gdy polecenia wykonywane są z katalogu rozwiązania.

#figure(
  ```sh
  dotnet restore

  # Wyświetlenie dostępnych migracji
  dotnet ef migrations list

  # Utworzenie lub aktualizacja bazy danych
  dotnet ef database update

  # Przykład utworzenia kolejnej migracji
  dotnet ef migrations add MigrationName --output-dir Data/Migrations
  ```,
  caption: "Polecenia narzędzia dotnet ef do zaządzania migracjami i bazą danych",
)

== Inicjalizacja danych początkowych

Za wprowadzanie danych początkowych odpowiada klasa `DbSeeder`. Metoda `Seed()` została zarejestrowana podczas konfiguracji kontekstu bazy danych za pomocą mechanizmu `UseSeeding()`.

#figure(
  ```cs
  builder.Services.AddDbContext<ApplicationDbContext>(options =>
      options.UseSqlite(connectionString).UseSeeding(DbSeeder.Seed)
  );
  ```,
  caption: "Fragment kodu użycia seedera bazy danych",
)

Mechanizm inicjalizacji umożliwia wprowadzenie czterech kategorii głównych, dwudziestu podkategorii oraz czterdziestu przykładowych produktów. Przed uzupełnieniem każdego zbioru danych sprawdzane jest, czy odpowiadająca mu tabela jest pusta.

Podczas uruchamiania aplikacji wywoływana jest również metoda `DbSeeder.CreateAdminUser()`. Odpowiada ona za utworzenie ról Admin i User, utworzenie domyślnego konta administratora, jeżeli nie istnieje, oraz przypisanie mu roli Admin.

Rola User jest tworzona w bazie danych, jednak podczas standardowej rejestracji nie jest automatycznie przypisywana użytkownikom.

#pagebreak()

= Kontrolery i widoki

Aplikacja Pawsy została wykonana w architekturze MVC (Model-View-Controller). Model reprezentuje dane aplikacji, kontrolery odpowiadają za obsługę żądań HTTP i wykonywanie operacji, natomiast widoki Razor odpowiadają za generowanie interfejsu użytkownika.

Operacje związane z koszykiem, listą ulubionych oraz podglądem zamówienia realizowane są dodatkowo po stronie przeglądarki za pomocą JavaScript i Web Storage API.

#figure(
  mermaid(read("diagramy/arch-aplikacji.mmd")),
  caption: "Architektura aplikacji",
)

== Kontrolery części publicznej

Kontrolery części publicznej znajdują się w katalogu `Controllers`. Odpowiadają~za udostępnianie katalogu, obsługę konta użytkownika oraz proces składania zamówienia.

#figure(
  table(
    columns: (1fr, 1fr, 2fr),
    inset: 8pt,
    stroke: 0.3pt,
    table.header(
      table.cell(align: center)[*Kontroler*],
      table.cell(align: center)[*Akcje*],
      table.cell(align: center)[*Odpowiedzialność*],
    ),
    [HomeController], [Index, Privacy, Error], [Strona główna, pomocniczy widok polityki prywatności i obsługa błędów],
    [ProductController], [Index, Details], [Pobieranie katalogu oraz szczegółów produktu],
    [FavoritesController], [Index], [Udostępnianie widoku listy ulubionych],
    [CartController], [Index], [Udostępnianie widoku koszyka],
    [AccountController], [Login, Register, Logout], [Uwierzytelnianie, rejestracja i wylogowanie],
    [UserProfileController], [Index], [Pobieranie danych zalogowanego użytkownika],
    [CheckoutController], [Index, Confirmation, Details], [Formularz, potwierdzenie i szczegóły zamówienia],
    [OrdersController], [Create], [Walidacja i zapis zamówienia w bazie danych],
  ),
  caption: "Wykaz kontrolerów cześci publicznej aplikacji i ich odpowiedzialności",
)

== Kontrolery panelu administracyjnego

Panel administracyjny został wydzielony za pomocą mechanizmu `Areas`. Jego~kontrolery znajdują się w katalogu `Areas/Admin/Controllers`.

#figure(
  table(
    columns: (1.5fr, 2fr),
    inset: 8pt,
    stroke: 0.3pt,
    table.header(
      table.cell(align: center)[*Kontroler*],
      table.cell(align: center)[*Odpowiedzialność*],
    ),
    [AdminController],
    [Abstrakcyjna klasa bazowa kontrolerów administracyjnych, definiująca autoryzację i ochronę anty-CSRF],

    [DashboardController], [Wyświetlanie liczby produktów, kategorii i podkategorii],
    [ProductsController], [Operacje CRUD dotyczące produktów],
    [ProductCategoriesController], [Operacje CRUD dotyczące kategorii],
    [ProductSubcategoriesController], [Operacje CRUD dotyczące podkategorii],
  ),
  caption: "Wykaz kontrolerów panelu administracyjnego i ich odpowiedzialności",
)

Hierarchię kontrolerów panelu administracyjnego przedstawiono na rysunku @hier-panelu-admin.

#figure(
  mermaid(read("diagramy/cd-hierarchia-kontrolerow-admin.mmd")),
  caption: "Hierarchia kontrolerów panelu administracyjnego",
) <hier-panelu-admin>

Wspólne wymagania bezpieczeństwa zdefiniowano w klasie bazowej:

#figure(
  ```cs
  [Area("Admin")]
  [Authorize(Roles = "Admin")]
  [AutoValidateAntiforgeryToken]
  public abstract class AdminController : Controller;
  ```,
  caption: "Definicja klasy bazowej dla kontrolerów w stefie Admin",
)

#pagebreak()

= Funkcjonowanie aplikacji

== Strona główna i nawigacja

Strona główna stanowi punkt wejścia do aplikacji. Zawiera karuzelę banerów, sekcję promocyjną oraz odnośniki umożliwiające przejście do katalogu produktów.

Karuzela umożliwia automatyczną oraz ręczną zmianę banerów. Menu nawigacyjne zapewnia dostęp do kategorii produktów, promocji, profilu użytkownika, ulubionych oraz koszyka.

#figure(
  image("images/strona-glowna.png"),
  caption: "Strona główna sklepu Pawsy",
)

#figure(
  image("images/menu-mobile.png", height: 33%),
  caption: "Rozwinięte menu nawigacyjne w widoku mobilnym",
)

== Katalog produktów

Kontroler `ProductController` pobiera produkty wraz z powiązanymi kategoriami i~podkategoriami.

Każda karta zawiera zdjęcie, nazwę, podkategorię, cenę oraz przyciski umożliwiające dodanie produktu do koszyka i listy ulubionych. W przypadku aktywnej promocji prezentowana jest również cena regularna i procentowa wartość obniżki.

Wybór kategorii odbywa się za pomocą parametru category przekazywanego w~adresie URL.

#figure(
  image("images/strona-kategoria.png"),
  caption: "Katalog produktów wraz z panelem filtrowania",
)

#pagebreak()
== Szczegóły produktu

Po wybraniu produktu użytkownik przechodzi do widoku szczegółowego.

Użytkownik może również udostępnić adres produktu za pomocą mechanizmu Web Share API lub skopiować go do schowka

#figure(
  image("images/szczegoly-produktu.png"),
  caption: "Widok szczegółów produktu",
)

#pagebreak()
== Lista ulubionych produktów

Funkcjonalność ulubionych umożliwia zapisywanie wybranych produktów bez konieczności logowania. Użytkownik może dodawać i usuwać produkty z listy poprzez przycisk znajdujący się na karcie produktu lub stronie szczegółów. Widok ulubionych umożliwia również dodawanie zapisanych produktów bezpośrednio do koszyka oraz wyczyszczenie całej listy po potwierdzeniu operacji.

#figure(
  image("images/ulubione.png"),
  caption: "Lista ulubionych produktów",
)

#pagebreak()
== Obsługa koszyka

Koszyk przechowywany jest w pamięci lokalnej przeglądarki. Dodanie produktu powoduje utworzenie nowej pozycji lub zwiększenie ilości istniejącej pozycji o~podanym identyfikatorze. Użytkownik może zwiększać i zmniejszać liczbę sztuk, usuwać pojedyncze produkty oraz opróżniać cały koszyk po potwierdzeniu operacji.

Zmniejszenie ilości produktu do zera powoduje usunięcie pozycji. Po każdej zmianie aktualizowana jest zawartość koszyka, łączna wartość produktów oraz licznik wyświetlany w nagłówku aplikacji.

#figure(
  image("images/koszyk.png", height: 69%),
  caption: "Koszyk zawierający produkty i podsumowanie ich wartości",
)

== Formularz zamówienia

Formularz zamówienia umożliwia wprowadzenie danych kontaktowych, określenie sposobu dostawy, podanie adresu oraz dodatkowych uwag. Jedyną dostępną metodą płatności jest płatność przy odbiorze.

#figure(
  image("images/zamowienie.png", height: 86%),
  caption: "Formularz zamówienia z wybraną dostawą kurierską",
)


== Rejestracja użytkownika

Formularz rejestracji umożliwia utworzenie konta poprzez podanie imienia i~nazwiska, nazwy użytkownika, adresu e-mail oraz hasła.

Po pomyślnym utworzeniu konta użytkownik zostaje automatycznie zalogowany i~przekierowany na stronę główną.

#figure(
  image("images/rejestracja.png", height: 33%),
  caption: "Formularz rejestracji użytkownika",
)

#figure(
  image("images/rejestracja-invalid.png", height: 33%),
  caption: "Komunikaty walidacji formularza rejestracji",
)

#pagebreak()

= Propozycje rozbudowy systemu

Istotnym kierunkiem rozbudowy jest rozszerzenie modelu zamówień o dane kontaktowe, adres dostawy, koszty oraz status realizacji, a także zapewnienie spójności cen pomiędzy bazą danych a podsumowaniem zamówienia. Warto również wprowadzić historię zamówień, płatności elektroniczne oraz synchronizację koszyka i ulubionych z kontem użytkownika.

Panel administracyjny można rozszerzyć o zarządzanie zamówieniami, kontrolę stanów magazynowych oraz przesyłanie zdjęć produktów. W zakresie obsługi konta zasadne byłoby wprowadzenie edycji danych, zmiany hasła i odzyskiwania dostępu.

Dalsze prace techniczne powinny uwzględniać poprawę bezpieczeństwa konfiguracji, wprowadzenie testów automatycznych oraz przeprowadzenie audytu dostępności cyfrowej aplikacji.
