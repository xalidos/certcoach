# Fəsil 2: Software arxitekturasının əsasları (Software Architecture Fundamentals)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> Bu fəslin əsas ideyası
> Hər proqram sisteminin arxitekturası var, istəsən də, istəməsən də. Sual yalnız budur: o, **düşünülərək dizayn edilib** (explicit), yoxsa **özbaşına əmələ gəlib** (implicit)? Bu fəsil əsas terminləri verir: system, building block, interface, view, stakeholder, architectural level. Sonrakı fəsillərin hamısı bu terminlərin üzərində qurulur. İmtahanın "Basic Concepts" hissəsi bu fəsildən gəlir.

## Giriş: niyə layihələr uğursuz olur?

Proqram layihələri çox vaxt **gec bitir, baha başa gəlir və tez-tez uğursuz olur**. Standish Group-un hər il çıxan **CHAOS Report**-u bunu göstərir. Hesabata tənqid olsa da, başqa ölçmələr də oxşar nəticə verir.

### "Magic rectangle" (sehrli düzbucaqlı)

Uğurlu layihə 4 parametri eyni anda tarazlaşdırmalıdır:

| Parametr | Mənası |
| **Time** (vaxt) | Vaxtında təhvil |
| **Effort / cost** (səy, xərc) | Büdcə daxilində |
| **Functionality** (funksionallıq) | Lazım olan funksiyalar |
| **Quality** (keyfiyyət) | Tələb olunan keyfiyyət |

Problem: bunlardan birini yaxşılaşdıranda o birilər pisləşir. Biz hələ də yüksək keyfiyyətli proqramı **təkrarlana bilən şəkildə**, lazımi funksionallıqla, münasib qiymətə və vaxtında yarada bilmirik.

!img assets/images/cpsa_f/02-01-magic-rectangle.webp | Şəkil 2.1. Magic rectangle: vaxt, xərc, funksionallıq və keyfiyyət bir-birini çəkir

### Niyə arxitektura həlledicidir?

Uğurun iki əsas amili: **requirements engineering** və **architecture design**. Hər ikisində təhlükə böyükdür, çünki **çox uzunmüddətli təsiri olan qərarlar** layihənin **əvvəlində**, bilik hələ az olanda verilir. Bu qərarların nəticəsi çox vaxt xeyli sonra görünür.

Arxitektura milyonlarla sətir kodu elə strukturlaşdırmalıdır ki, nəticədə lazımi funksionallıq, istənilən keyfiyyətlə, büdcədə və vaxtında olsun.

## 2.1 iSAQB kurrikulumu ilə əlaqə

Bu fəsil kurrikulumun 1-ci bölməsini (Basic concepts) əhatə edir. Kitabdakı öyrənmə məqsədləri (learning goals):

| LG | Mövzu |
| LG 1-1 | Software arxitekturasının təriflərini müzakirə etmək |
| LG 1-2 | Arxitekturanın məqsəd və faydalarını başa düşmək |
| LG 1-3 | Arxitekturanı software lifecycle-ın bir hissəsi kimi görmək |
| LG 1-4 | Arxitektin vəzifə və məsuliyyətləri |
| LG 1-5 | Arxitektin rolunu digər stakeholder-lərlə əlaqələndirmək |
| LG 1-6 | Development approach (inkişaf yanaşması) ilə arxitektura arasındakı əlaqə |
| LG 1-7 | Qısamüddətli və uzunmüddətli məqsədləri ayırmaq |
| LG 1-8 | Açıq ifadələri (explicit) və gizli fərziyyələri (implicit) ayırmaq |
| LG 1-9 | Böyük arxitektura kontekstində arxitektin məsuliyyəti |
| LG 1-10 | IT sistem növlərini ayırmaq |
| LG 1-11 | Paylanmış sistemlərin çətinlikləri (Fəsil 3-də) |

>> Qeyd
> Rəsmi kurrikulumun daha yeni versiyasında LG nömrələri və adları bir az fərqli ola bilər. Mövzular isə eynidir. Sual hazırlayanda mövzunu yadda saxla, nömrəni yox.

## 2.2 Software-intensive sistemlər və arxitektura

### 2.2.1 Software-intensive system nədir?

Əvvəl iki termin: **system** və **software**. Kitab hər ikisi üçün IEEE 610.12-1990 standartından təriflər götürür.

**System** (IEEE): müəyyən funksiyanı yerinə yetirmək üçün təşkil edilmiş **komponentlər toplusu**. Buradan iki vacib nəticə çıxır:

- Sistem **hissələrə bölünə bilir** (building blocks: hardware, software, mexaniki hissələr)
- Sistemin **məqsədi** var

**Software** (IEEE): kompüter proqramları, prosedurlar və mümkün olan **sənədləşmə və data**. Yəni proqram təminatı təkcə kod faylları deyil. Bura daxildir:

- Konfiqurasiya skriptləri
- Sənədlər (məsələn, arxitektura təsviri)
- Data (məsələn, verilənlər bazasına ilkin master data)

**Software-intensive system** (kitabın tərifi, öz sözlərimlə): elə təşkil edilmiş building block-lar toplusudur ki, birlikdə sistemin məqsədinə xidmət edirlər. Bu building block-ların tamamilə və ya əsasən proqramdan ibarət olanları **əsas vəzifələri** yerinə yetirir. Proqram hissəsi isə proqramlar, prosedurlar, data və sənədlərdən ibarətdir.

>> Praktiki nümunə
> Səyahət sifarişi platforması: web API, mobil tətbiq, SQL Server bazası, Azure-dakı konfiqurasiya, deploy skriptləri və sənədlər. Hamısı birlikdə bir software-intensive sistemdir. Sistemin məqsədini (səyahət sifarişi) əsasən proqram hissələri yerinə yetirir.

### 2.2.2 Proqram sistemlərinin növləri (Side Note)

Bu bölmə kitabda "Side Note" kimi göstərilib, amma **LG "Differentiate types of IT systems"** ilə bağlıdır, ona görə əsas fikirləri bil.

Proqramı müxtəlif cür təsnif etmək olar, hər təsnifat bir xüsusiyyətə fokuslanır:

- IEEE-yə görə: **application software** (tətbiq), **support software** (dəstək), **system software** (sistem)
- **Standard software** (hazır məhsul) və **custom / individual software** (sifarişlə yazılan)
- Ölçüyə görə (kiçik, orta, böyük), sahəyə görə (bank, avtomobil, tibb)

Vacib nöqtə: təsnifat **baxış bucağından asılıdır**. Məsələn, web brauzer adi istifadəçi üçün application software-dir, amma brauzer üçün plugin yazan proqramçı üçün system software-dir. Ona görə təsnifat çoxölçülüdür və həmişə birmənalı deyil.

Təsnifat niyə faydalıdır? Çünki sistemin növündən arxitektura haqqında **ilkin nəticə** çıxarmaq olar. İdeal halda hər kateqoriya üçün hazır yanaşmalar kataloqu olardı. Real həyatda belə standart kataloq yoxdur, hər arxitekt və şirkət öz təcrübə bazasını özü toplayır.

### Üç əsas kateqoriya

| Kateqoriya | Xüsusiyyəti | Nümunələr | Tipik arxitektura | Tipik problem |
| **Information system** (informasiya sistemi) | Böyük həcmdə data və mürəkkəb data strukturları, minlərlə eyni anda istifadəçi | Sığorta sistemi, SAP, CAD, ERP, bank sistemi | **Layered architecture** (laylı) | Data management, **transaction** idarəsi |
| **Embedded system** (daxili/gömülü sistem) | Fiziki obyektin içində, məhdud hardware resursu, təhlükəsizlik və etibarlılıq kritikdir | Paltaryuyan, airbag, istehsal xətti, parking assistant | Aktiv proseslər / modullar, şəbəkə (bus) üzərindən **zəif bağlı** | Proseslərin **scheduling**-i, şəbəkə yükü |
| **Mobile system** (mobil sistem) | Yarı-avtonom, interaktiv, mərkəzi sistemlə **sinxronlaşır**, amma əlaqə **həmişə olmur** | Smartfon, avtonom robot, sensor şəbəkəsi | Aktiv proseslər, əsasən **shared memory** ilə ünsiyyət (bir prosessor) | Zəngin UI ilə məhdud resurs və sensor funksiyaları arasında balans |

Müasir sistemlər çox vaxt bir neçə kateqoriyanı birləşdirir (məsələn, sığorta sistemi + agent üçün mobil tətbiq). Yenə də hər sistemin **əsas fokusu** olur və arxitekt bunu bilməlidir, çünki hər kateqoriyanın öz tipik pattern-ləri və problemləri var.

!img assets/images/cpsa_f/02-02-system-categories.webp | Şəkil 2.2. Proqram sistemlərinin 3 əsas kateqoriyası

### 2.2.3 Arxitektura niyə bu qədər vacibdir?

Arxitektura magic rectangle-ın hər 4 parametrinə birbaşa təsir edir.

**Hər sistemin arxitekturası var.** Memarın iştirakı olmadan tikilmiş bina kimi, açıq dizayn edilməsə belə proqramın da arxitekturası var. Səbəb sadədir: tərifə görə sistem building block-lardan ibarətdir və onlar bir-biri ilə əlaqəlidir. Bu struktur elə arxitekturadır. Yəni arxitektura **implicit** (gizli, özbaşına) və ya **explicit** (açıq, düşünülmüş) olur.

**Arxitektura dəyişikliklərin çərçivəsini müəyyən edir.** Binada **daşıyıcı divarlar** (load-bearing elements) var. Daşıyıcı olmayan divarı sökmək asandır. Daşıyıcı divara toxunmaq isə riskli, bahalı və proqnozlaşdırılması çətindir. Proqramda da eynidir:

- Arxitektura sistemin **kritik elementlərini** müəyyən edir
- Tələblər həmişə dəyişir (layihə zamanı da, sonra da)
- Dəyişiklik kritik elementlərə toxunmursa, asan həyata keçirilir
- Toxunursa, xərc, vaxt və keyfiyyəti qiymətləndirmək çox çətinləşir, fayda-xərc nisbəti adətən pis olur

>> Yadda saxla
> Yaxşı arxitektura mövcud funksiyaları dəyişməyi və yeni funksiya əlavə etməyi **mövcud keyfiyyəti pozmadan** asanlaşdırır.

!img assets/images/cpsa_f/02-03-load-bearing-walls.webp | Şəkil 2.3. Yükdaşıyan divar kimi: arxitektura qərarlarını sonradan dəyişmək çətin və bahalıdır

## 2.3 Software arxitekturasının əsas anlayışları

Arxitektura sistemin **əsas strukturlarını, ümumi texniki konseplərini və dizayn qərarlarını** müəyyən edir. Onu bir növ **tikinti planı** kimi düşünmək olar. Vacib:

- Arxitektura **detallı dizayn deyil**. O, tələblərdən hazır sistemə qədər həll yolunu göstərir
- **Qərarların səbəbləri** (rationale) mümkün qədər sənədləşdirilməlidir, çünki arxitektura seçimi keyfiyyətə (maintainability, extensibility, performance) çox təsir edir

### 2.3.1 Software architecture nədir?

**Vahid, hamının qəbul etdiyi tərif yoxdur.** Carnegie Mellon Universitetinin Software Engineering Institute (SEI) **150-dən çox** tərif toplayıb. Amma təriflər arasında getdikcə **konsensus** yaranır.

Kitabdakı qısa, maraqlı tərif (Andreas Rausch): *"Software architecture is a framework for change."* Yəni arxitektura dəyişiklik üçün çərçivədir.

**ISO/IEC/IEEE 42010** standartının tərifinin mənası: sistemin ətraf mühitindəki **fundamental konsepsiya və xüsusiyyətləri**, bunlar sistemin **elementlərində, onların əlaqələrində**, həmçinin **dizayn və təkamül prinsiplərində** ifadə olunur.

Kitab bu tərifi iki şeylə tamamlayır: **interface** və **development organization** (inkişaf təşkilatı). Kitabın tərifinin mənası:

- Arxitektura sistemin təşkili üçün **fundamental prinsip və qaydaları** müəyyən edir
- Sistemi **building block-lara və interface-lərə** bölür, onların bir-biri ilə və **ətraf mühitlə** əlaqəsini təyin edir
- Bütün **lifecycle** üçün (analiz, dizayn, implementasiya, istismar, genişləndirmə) developer və operator üçün göstərişlər verir

### Tərifin iki aspekti

| Aspekt | Mənası |
| **Constructive** (konstruktiv, struktur) | Sistemin quruluşu: building block-lar, interface-lər, onların əlaqələri və ətraf mühit |
| **Procedural** (prosedur) | Developer-lərə və lifecycle-a təsir: hansı prinsip və qaydalara əməl ediləcək |

Nəticə: arxitekturanın məqsədləri **layihə məqsədlərindən uzunmüddətli** ola bilər. Layihə 1 il çəkir, sistem isə 10 il yaşayır. Arxitekturaya qoyulan investisiya bəzən yalnız layihə bitəndən sonra özünü doğruldur. Bu, **LG "short-term vs long-term goals"** ilə birbaşa bağlıdır.

>> Arxitektura nə deyil
> Kitabın 2.5-dəki qeydi: arxitektura **həllin özü deyil**, həllin **dizaynı və təsviridir**.

### Arxitekturanın faydaları (LG 1-2)

- Proqramın yaradılmasını və saxlanmasını, xüsusən implementasiyanı dəstəkləyir
- Tələblərin yerinə yetirilməsinə kömək edir
- Sistemi başa düşməyə kömək edir, hər stakeholder-ə ona uyğun baxış verir
- **Mürəkkəbliyi azaldır** (complexity reduction)
- İmplementasiya və istismar üçün arxitektura baxımından vacib qaydaları müəyyən edir


### 2.3.2 Building blocks, interfaces və configurations

Bu bölmə imtahan üçün çox vacibdir.

### Interface nədir?

Müxtəlif mühəndislər (elektrik, mexanika, proqramçı) "interface" deyəndə fərqli şeylər başa düşürlər. Kitabın tərifinin mənası:

**Interface**: sistemə və ya onun building block-larına **dəqiq müəyyən edilmiş giriş nöqtəsidir** (well-defined access point). Bu giriş nöqtəsinin xüsusiyyətləri mümkün qədər dəqiq təsvir olunmalıdır:

- Syntax (adı, metodlar, parametrlər, qaytarılan dəyər)
- Data strukturları
- **Funksional davranış** (nə edir)
- **Error behavior** (xəta zamanı necə davranır)
- **Non-functional xüsusiyyətlər** (sürət, yük və s.)
- İstifadə protokolu, texnologiyalar, protokollar, access modifier-lər, fayl formatları, şərtlər, semantika

C# və Java-dakı `interface` yalnız **syntax**-ı (metod adları, parametrlər, return type) təsvir edir. Davranış, performans, xətalar ayrıca sənəddə yazılmalıdır.

>> Kitabdakı nümunənin ideyası
> Java-nın `Collection` interface-i yaxşı sənədləşdirilib, amma element əlavə etməyin **nə qədər vaxt aparacağı** haqqında heç nə demir. Böyük data ilə işləyəndə bu çox vacibdir, ona görə proqramçı `ArrayList` və ya `LinkedList` arasında **implementasiyanı bilərək** seçməlidir. Deməli, interface implementasiyanı **tam gizlədə bilmir**. C#-da eyni şey: `IList<T>` arxasında `List<T>` və ya başqa implementasiya fərqli performans verir.

Nəticə: **tam interface təsviri adətən mümkün deyil.** Arxitekt hansı aspektlərin bu layihə üçün vacib olduğuna qərar verir və onları təsvir edir.

### Building block nədir?

Kitab "component" sözünün əvəzinə **building block** (tikinti bloku) terminini işlədir, çünki "component" müxtəlif adamlar üçün fərqli məna daşıyır (UML component, package, JavaBean). Building block ümumi termindir, component isə onun xüsusi formasıdır.

Building block arxitekturanın **statik strukturunun əsas elementidir**. Mahiyyətcə **mənbə kodun abstraksiyasıdır**:

| Ölçü | Nümunələr |
| Kiçik | Funksiya, class, modul |
| Orta | Package, library |
| Böyük | Subsystem, layer, framework, proqram |
| Digər | Skript, konfiqurasiya, data strukturu, DB cədvəli, mapping təsviri |

Building block-lar özləri başqa building block-lardan ibarət ola bilər.

!img assets/images/cpsa_f/02-04-building-block-sizes.webp | Şəkil 2.4. Building block ölçüləri. Qeyd: "Other" qrupu (skript, konfiqurasiya, DB cədvəli) ölçücə böyük deyil, sadəcə ayrı növdür

### Building block-un 3 əsas xüsusiyyəti

| Xüsusiyyət | İzah |
| **Provided and required interfaces** (təqdim olunan və tələb olunan interface-lər) | Blok öz **provided** interface-lərini bir **müqavilə** (contract) kimi zəmanət verir. Amma bu zəmanət yalnız onun **required** interface-ləri uyğun konfiqurasiyada təmin olunanda keçərlidir |
| **Encapsulation and interchangeability** (inkapsulyasiya və əvəzlənə bilmə) | Blok implementasiyanı interface-lərin arxasında gizlədir. Ona görə eyni interface-ləri təqdim edən (və tələb edən) başqa blokla **əvəz oluna bilər** |
| **Configuration and hierarchical (de)composition** (konfiqurasiya və iyerarxik bölmə) | Blok başqa alt blokların konfiqurasiyasından qurula bilər. Böyük blok xarici interface-ləri daxili bloklara **delegate** edə bilər |

Bloku əvəz edəndə təkcə provided deyil, **required interface-ləri də** nəzərə al, çünki yan təsirlər ola bilər. Blok ətraf mühit haqqında **mümkün qədər az fərziyyə** etməli, etdiyi fərziyyələr isə **açıq sənədləşdirilməlidir**.

>> .NET nümunəsi
> `OrderService` sinfi `IOrderService` interface-ini təqdim edir (provided) və işləmək üçün `IPaymentGateway` və `IOrderRepository` tələb edir (required). DI container konfiqurasiyada bunları bağlayır. `IPaymentGateway` üçün Stripe implementasiyasını başqa provayderlə əvəz etmək olar: bu, interchangeability-dir.

!img assets/images/cpsa_f/02-05-provided-required-interfaces.webp | Şəkil 2.5. Provided (lollipop) və required (socket) interface-lər

### Building block-a 3 baxış: black box, gray box, white box

| Baxış | Nə görünür | Kimin baxışıdır | UML ilə |
| **Black box** | Yalnız provided və required interface-lər. Daxili detallar gizlidir (**information hiding**) | Blokdan **istifadə edən** | Component diagram |
| **Gray box** | Əlavə, əsasən **texniki** interface-lər: konfiqurasiya, runtime mühiti ilə əlaqə | Bloku **konfiqurasiya edən** | Deployment (distribution) diagram |
| **White box** (glass box) | Daxili struktur: alt bloklar, onların konfiqurasiyası, interface-lərin içəriyə necə ötürüldüyü | Bloku **implementasiya edən** | Composite structure diagram |

!img assets/images/cpsa_f/02-06-black-gray-white-box.webp | Şəkil 2.6. Building block-a 3 baxış: black box, gray box, white box

### İyerarxik bölmə necə işləyir?

- A blokunun black box görünüşü var. Onun white box görünüşündə A alt bloklara (B1, B2, B3) bölünür
- White box-dakı `b1: B1` kimi elementlər əslində **placeholder**-dir (UML-də "part"). Onlar dəyişən kimidir: **tipi** (building block) və **dəyəri** (building block instance) var. `b1: B1` yalnız B1 tipli instance götürə bilər
- Eyni blok **bir neçə yerdə və fərqli səviyyələrdə** işlədilə bilər. Məsələn, XML parser həm A-nın, həm də B2-nin içində ola bilər
- İyerarxik bölmə **interface-lərə də aiddir**: xaricdəki interface içəridə hansısa alt bloka delegate olunmalıdır

!img assets/images/cpsa_f/02-07-hierarchical-decomposition.webp | Şəkil 2.7. İyerarxik bölmə: white box daxilində alt bloklar, interface delegation və eyni blokun təkrar istifadəsi

### Interface-i kim müəyyən edir?

| Növ | Kim müəyyən edir | Qeyd |
| **Standard interface** | Kənar üçüncü tərəf (standart) | Hər iki tərəf ona uyğunlaşır. Məs. HTTP, SQL, OAuth |
| **Provided interface** | Interface-i **təqdim edən** blok | Standartdan sonra ən çox yayılmış növ. Məs. bir kitabxananın API-si |
| **Required interface** | Interface-i **tələb edən** blok | Framework-lərdə çox olur: framework "mənə bu interface-i ver" deyir, sən onu implementasiya edirsən |
| **Independent interfaces** | Hər iki tərəf öz interface-ini müəyyən edir | Aralarına **adapter** lazımdır. Ən çox **decoupling** verir, müstəqil inkişaf və test mümkündür, amma **əlavə səy və vaxt** tələb edir |

Independent interface + adapter variantı inteqrasiya tapşırıqlarında uzunmüddətli həll kimi yaxşıdır. Müvəqqəti istifadə olunursa (paralel inkişaf üçün), adapteri sonra götürmək üçün **refactoring vaxtını planlaşdır**. Əks halda müvəqqəti həll **daimi** olur.

>> Required interface nümunəsi (.NET)
> ASP.NET Core sənə `IHostedService` və ya `IMiddleware` interface-ini verir. Bu interface-i framework (tələb edən tərəf) müəyyən edib, sən isə implementasiya edirsən. Framework sənin kodunu öz strukturuna belə qoşur.

!img assets/images/cpsa_f/02-08-who-defines-interface.webp | Şəkil 2.8. Interface-i kim müəyyən edir: 4 variant. Qeyd: UML-də provided interface lollipop (dairə), required interface isə socket (yarımdairə) ilə çəkilir


### 2.3.3 Arxitekturanı təsvir etmək üçün konsepsiyalar

Arxitektura **sənədləşdirilməyibsə**, faydası məhduddur. Yalnız sənədləşdirilmiş arxitektura davamlı şəkildə izah edilə, müzakirə edilə və inkişaf etdirilə bilər.

Arxitektura təkcə arxitektlərlə müzakirə olunmur. Müxtəlif maraq tərəfləri (**stakeholders**) ilə: müştərilər, istifadəçilər, developer-lər. Xüsusən developer-lər implementasiyaya aid hissələrdə mütləq iştirak etməlidir.

### ISO/IEC/IEEE 42010-un konseptual modeli

Bu standart arxitektura təsviri üçün konseptual model verir. Əsas elementlər və əlaqələr:

| Element | Mənası |
| **System of interest** | Təsvir etdiyimiz sistem. Ətraf mühitə təsir edir və ondan təsirlənir |
| **Architecture** | Sistemin arxitekturası (hər sistemin var) |
| **Architecture description** | Arxitekturanın təsviri. Standarta görə bir təsvir, amma o, **artefaktlar toplusudur** (bir neçə sənəd ola bilər) |
| **Stakeholder** | Sistemdə marağı olan şəxs və ya qrup |
| **Concern** (maraq, narahatlıq) | Stakeholder-in sistemlə bağlı marağı (məs. "sistem sürətli olacaqmı?", "nə qədər başa gələcək?") |
| **Architecture viewpoint** | Müəyyən növ view-u qurmaq, şərh etmək, analiz etmək üçün **qaydalar toplusu** (model növləri, notasiyalar, metodlar). Müəyyən concern-ləri əhatə edir |
| **Architecture view** | Arxitekturanı **bir və ya bir neçə stakeholder-in baxışından**, onların concern-lərinə cavab verərək, viewpoint-in qaydaları ilə göstərir. Bir və ya bir neçə **model**dən ibarətdir |
| **Architecture model / model kind** | View-un içindəki konkret modellər və onların növü |
| **Architecture rationale** | Qərarların **əsaslandırılması**: niyə bu qərar verildi |
| **Correspondence / correspondence rule** | Təsvirin elementləri arasındakı uyğunluq və onların qaydaları |

>> Viewpoint vs View fərqi (imtahanda qarışdırılır)
> **Viewpoint** = şablon, qaydalar ("deployment view necə çəkilir, hansı notasiya ilə"). **View** = konkret sistem üçün həmin qaydalarla hazırlanmış real təsvir ("bizim sistemin Azure-da deployment-i"). Viewpoint resept kimidir, view isə həmin reseptlə bişmiş yeməkdir.

!img assets/images/cpsa_f/02-09-iso-42010-model.webp | Şəkil 2.9. ISO/IEC/IEEE 42010 konseptual modeli (sadələşdirilmiş)

### View-ların mənası

Stakeholder-in **viewpoint**-i onun concern-ləri ilə müəyyən olunur. View arxitekturanın **proyeksiyasıdır**: lazımsız detalları atır, yalnız bu concern üçün vacib olanı saxlayır. Elə arxitekturanın əsas faydası da budur: **mürəkkəbliyi azaltmaq və detalları abstraktlaşdırmaq**.

Başqa yanaşmalar:

- **Kruchten-in 4+1 modeli**: view-lar müxtəlif diaqram növləri ilə müəyyən olunur. Məsələn, logical view building block-lara, process view proseslərə və onların ünsiyyətinə fokuslanır
- Ədəbiyyatda çoxlu "arxitektura" termini var: business process architecture, IT architecture, technical architecture, infrastructure architecture və s. Bu, terminoloji qarışıqlıq yaradır
- **Siedersleben-in "qan qrupları"** (Blood Groups): **A** (application, biznes məntiqi) və **T** (technical, texniki) hissələri. Qan qrupları kimi, onları **qarışdırmaq olmaz**. Yəni biznes məntiqi ilə texniki kod (DB, logging) bir sinifdə qarışmamalıdır
- **Zachman Framework**: arxitektura səviyyələrini iki ölçüdə ayırır (rollar və perspektivlər)

### Kitabın sadə konseptual modeli

Kitab bu qarışıqlıqdan çıxmaq üçün sadə model təklif edir:

- **Architectural description** bir neçə **architectural level**-dən ibarətdir
- Hər **architectural level** bir neçə **view**-u birləşdirir
- Hər **view** həm **diaqramlardan**, həm də **sərbəst mətndən** (free text) ibarətdir; diaqramlar **modellərdə** saxlanır

Məsələn, functional architectural level-də həm **statik view** (building block view, Fəsil 4.3.5), həm də **dinamik view** (runtime view, Fəsil 4.3.6) ola bilər. Sərbəst mətn mütləqdir, çünki qərarların səbəbləri (rationale) orada yazılır. Bəzi səviyyələr yalnız mətndən ibarət ola bilər.

### 2.3.4 Arxitektura təsviri və arxitektura səviyyələri

Bütün arxitektura metodlarında (TOGAF, RM-ODP, Zachman və s.) ortaq bir prinsip var: təsvir **iki ölçüdə** aparılır:

- **Perspective** (perspektiv): hansı sahəyə baxırıq (data, proseslər, servislər, proqramın təşkili; funksional və ya texniki)
- **Degree of abstraction** (abstraksiya dərəcəsi): ümumidən detala doğru addım-addım

Bu prinsipi başa düşsən, istənilən arxitektura framework-ündə rahat yol tapacaqsan.

### Kitabdakı 4 arxitektura səviyyəsi

| Səviyyə | Nədir | Nümunə |
| **Architectural style** (arxitektura üslubu) | Sistemin **mərkəzi metaforası**, ən abstrakt səviyyə | "Üç laylı web sistem, presentation-da MVC, data-da ORM"; SOA; pipes and filters batch sistemi |
| **Technical infrastructure** (texniki infrastruktur) | Şəbəkə profili, platforma | "Thin client, web və application server, relational DB"; deployment view; rich client; server daemon |
| **Functional architecture level** (A-architecture, application) | Funksional tələbləri həyata keçirən **biznes building block-ları** | Funksional klasterlər, entity-lər və servislər, biznes prosesləri. Məs. sığorta məhsulunun ümumi modeli |
| **Technical architecture level** (T-architecture) | **Non-functional** tələblər üçün **cross-cutting** texniki həllər | Persistence, transaction management, login, logging, versiyalama |

Səviyyələr bir-birinə təsir edir. Məsələn, T-architecture persistence və transaction konsepsiyası verir, A-architecture onu işlədir. Əks istiqamətdə, A-architecture hansı persistence imkanlarının lazım olduğunu deyir.

>> .NET nümunəsi
> Style: "Clean Architecture, ASP.NET Core Web API + Angular SPA". Infrastructure: "Azure App Service + Azure SQL + Redis". A-architecture: Booking, Payment, Customer modulları və onların servisləri. T-architecture: EF Core ilə persistence, Serilog ilə logging, JWT ilə authentication, audit üçün ümumi mexanizm. Booking modulu audit-i özü yazmır, T-səviyyəsindəki ümumi həlli işlədir.

!img assets/images/cpsa_f/02-10-architecture-levels.webp | Şəkil 2.10. Kitabdakı arxitektura səviyyələri: style, infrastructure, A- və T-architecture

### 2.3.5 Arxitektura və ətraf mühit (environment)

Arxitektura boşluqda yaranmır: ətraf mühitdən təsirlənir və ona təsir edir. Kitab "architecture" sözünü həddən artıq işlətməmək üçün ətrafdakı sahələrə **environment** və ya **landscape** deyir. 4 əsas ətraf sahə:

| Sahə | Arxitekturaya təsiri | Arxitekturanın ona təsiri | Rollar |
| **Project environment and project management** | Büdcə, vaxt, inkişaf yanaşması, digər layihə və tətbiqlər | Texniki risklər və planlama məlumatı verir | Menecment, layihə meneceri, keyfiyyət idarəsi |
| **Product management and requirements engineering** | Funksional və xüsusən **non-functional** tələblər, keyfiyyət məqsədləri, məhdudiyyətlər | Ziddiyyətli tələbləri aşkar edir, tələblərin dəyişməsinə təkan verir | Müştəri, istifadəçi, product manager, requirements analyst |
| **Execution platform and operation** | Mövcud platforma və istismar təşkilatı (mümkünsə onlardan istifadə et) | Yeni platforma və istismar tələbləri yarada bilər | Data center rəhbəri, administrator |
| **Tools and development environment** | Proqramlaşdırma dilləri, framework-lər, alətlər, komanda | Yeni alət və test infrastrukturu tələb edə bilər | Designer, programmer, tester |

Burada əsas fikir: hər əlaqə **iki tərəflidir** (two-way street).

!img assets/images/cpsa_f/02-11-environment-areas.webp | Şəkil 2.11. Arxitekturanın 4 ətraf sahəsi: hər əlaqə iki tərəflidir

### 2.3.6 Arxitekturanın keyfiyyəti və dəyəri

**Yaxşı arxitektura nədir?** Bass və həmkarlarının fikrincə: layihəyə və sistemə magic rectangle (xərc, vaxt, funksionallıq, keyfiyyət) daxilində öz məqsədlərinə çatmağa imkan verən, **lifecycle-ı da nəzərə alan** arxitektura.

Arxitekturanın keyfiyyəti **subyektivdir**, kimin qiymətləndirdiyindən asılıdır. Arxitektura yalnız **konkret** məqsədlər, məhdudiyyətlər və tələblər kontekstində qiymətləndirilə bilər. Universal "yaxşı arxitektura" yoxdur.

### ISO 25010 keyfiyyət xüsusiyyətləri

Tələblər çox vaxt tam yazılmır. Başlanğıc nöqtəsi kimi **ISO/IEC 25010** standartının 8 əsas xüsusiyyətinə bax (ətraflı Fəsil 5-də):

| İngiliscə | Azərbaycanca |
| Functional suitability | Funksional uyğunluq |
| Reliability | Etibarlılıq |
| Usability | İstifadə rahatlığı |
| Performance efficiency | Performans səmərəliliyi |
| Security | Təhlükəsizlik |
| Maintainability | Saxlanıla bilmə (dəstəklənmə) |
| Compatibility | Uyğunluq (digər sistemlərlə) |
| Portability | Daşına bilmə |

Tələblərin tamlığını yoxlamaq üçün başqa bir siyahı: **FURPS** = Functionality, Usability, Reliability, Performance, Supportability.

### Explicit və implicit tələblər (LG 1-8)

Açıq yazılmış tələblərdən başqa, hər layihədə **gizli (implicit)** məqsəd, məhdudiyyət və tələblər var. Onları **açıq (explicit)** etmək lazımdır, əks halda arxitekturada nəzərə alınmayacaq. Kitabdakı nümunələrin ideyası:

- Şirkətdə standart DBMS var, lisenziyası alınıb, istismarı qurulub. Heç kim yazmayıb, amma faktiki olaraq **məcburi** məhdudiyyətdir
- Bazara çıxma vaxtı (time-to-market) ilə bağlı deyilməmiş gözlənti arxitekturadan **inkremental inkişafı dəstəkləməyi** tələb edir

>> Yadda saxla
> Gizli fərziyyələr stakeholder-lər arasında **anlaşılmazlığa** səbəb olur. Arxitektin işi fərziyyələri **açıq yazmaq** və təsdiq etdirməkdir.

### İstifadəçinin görmədiyi keyfiyyət

Bəzi keyfiyyətlər istifadəçiyə birbaşa görünmür (kitabdakı nümunə: avtomobil hissələrinin gələcəkdə təkrar emalı asan olsun deyə dizaynı). Arxitekturada da belə **daxili keyfiyyət məqsədləri** var:

- Arxitektura **başa düşülən**, şəffaf olmalıdır, sənədləri **aktual** olmalıdır və **düzgün implementasiya** edilməlidir
- İnkişafı asanlaşdırmalı və layihənin yaxşı təşkilini dəstəkləməlidir
- Sadə və qənaətcil istismar, genişlənə bilmə və saxlanıla bilmə
- Mövcud building block-ların mümkün qədər **təkrar istifadəsi** (reuse)


## 2.4 Arxitektura dizaynına quş baxışı

### Twin Peaks Model

Requirements engineering və architecture design-ı **ayrı-ayrı** aparmaq kifayət deyil. Onlar bir-birinə təsir etməli və **iterativ** şəkildə birlikdə işləməlidir. **Twin Peaks Model** (Nuseibeh) bunu göstərir: iki "zirvə" (tələblər və arxitektura) paralel olaraq ümumidən detala doğru inkişaf edir və bir-birinə daim təsir edir.

Niyə vacibdir:

- Tələblərin **xərcini** real qiymətləndirmək yalnız ilkin arxitektura olanda mümkündür
- Müştəri xərci görəndə bəzən **bəzi tələblərdən imtina edir**
- Fərqli dizayn variantları tələblərin **kifayət qədər dəqiq olmadığını** göstərə bilər

!img assets/images/cpsa_f/02-12-twin-peaks.webp | Şəkil 2.12. Twin Peaks: tələblər və arxitektura paralel, ümumidən detala doğru inkişaf edir

### 2.4.1 Arxitektura dizaynının məqsədi

Əsas vəzifə: requirements engineering-in verdiyi funksional və qeyri-funksional tələbləri həyata keçirən **həll yolunu tapmaq**. Bu, birtərəfli yol deyil, daimi **kompromisdir**: bir tərəfdə tələblər siyahısı, digər tərəfdə arxitektin bildiyi mövcud həllər və building block-lar.

Arxitekt sistemin "tikinti planını" stakeholder-lərlə (requirements engineer, müştəri, istifadəçi, developer, tester, administrator) **birlikdə** hazırlayır. Həmçinin:

- Digər sistemlərə interface-ləri, təşkilatları, platformanı və infrastrukturu nəzərə alır (4 ətraf sahə)
- Sistemin **bütün lifecycle**-ını nəzərə alır. Arxitektura həmişə bir yerdə çeviklik əldə etmək üçün başqa yerdə **investisiyadır**, bu investisiyanın özünü doğrultması üçün lifecycle-ı bilmək lazımdır

!img assets/images/cpsa_f/02-14-architect-bridge.webp | Şəkil 2.13. Arxitekt tələblər (biznes) ilə həll (developer-lər) arasında körpüdür

### 2.4.2 Dizayn prosesinin ümumi mənzərəsi

Arxitektura **qapalı qapılar arxasında** yaradılmır, komanda işidir. Ona görə ortaq lüğət lazımdır (interface, building block nədir və s.).

Dizayn prosesi **xətti (ardıcıl) deyil**. Hətta "iterativ" sözü də onu tam təsvir etmir. Kitab dizaynı **bərabər çəkili 4 fəaliyyətə** bölür:

| Fəaliyyət | Nə edilir |
| **1. Analyzing requirements and constraints** (tələb və məhdudiyyətlərin analizi) | Məqsədləri, məhdudiyyətləri, funksional və xüsusən **non-functional** tələbləri analiz etmək. Tələblərin keyfiyyətini, çevikliyini (stakeholder dəyişikliyə açıqdır?) və dəyişkənliyini (zamanla xarici təsirlə dəyişəcək?) yoxlamaq. **Boşluqları tapmaq**. Hamı üçün ilkin architectural style və infrastruktur anlayışı yaratmaq |
| **2. Designing architecture views and technical concepts** (view-ların və texniki konseplərin dizaynı) | Arxitekturanı detallandırmaq: funksional tələbləri A-səviyyəyə bölmək, non-functional tələblər üçün T-səviyyədə **cross-cutting** həllər dizayn etmək və sənədləşdirmək |
| **3. Evaluating architecture and design decisions** (qərarların qiymətləndirilməsi) | Keyfiyyət yoxlaması: review, texniki prototip, test, analiz. Ən vacibi: tələblərdən **konkret ssenarilər** çıxarmaq (Fəsil 5) |
| **4. Examining and guiding the implementation** (implementasiyanı müşayiət və yoxlama) | Arxitekturanı hamıya **başa düşülən** şəkildə izah etmək (müştəriyə bir detal səviyyəsində, developer-ə başqa). İmplementasiya zamanı problemləri, təkmilləşdirmələri, xətaları birlikdə müəyyən etmək |

Bu fəaliyyətlər üçün **alət dəstəyi** də lazımdır (tələblərin idarəsi, modellər, sənədlər, keyfiyyət, ünsiyyət). Alətlər mümkün qədər bir-birinə **inteqrasiya** olunmalıdır (Fəsil 6).

!img assets/images/cpsa_f/02-13-design-activities.webp | Şəkil 2.14. Dizaynın 4 bərabərhüquqlu fəaliyyəti, sabit ardıcıllıq yoxdur

### 2.4.3 Fəaliyyətlər və abstraksiya səviyyələrinin qarşılıqlı əlaqəsi

Arxitekt 4 fəaliyyəti layihənin ehtiyacına görə **istənilən ardıcıllıqla** yerinə yetirir. Bu zaman abstraksiya səviyyələri arasında daim **yuxarı-aşağı** (top-down və bottom-up) hərəkət edir:

- Ən yuxarı: ətraf sahələrin tələb və məhdudiyyətləri
- Arxitektura: architectural style və technical infrastructure, sonra functional və technical architecture levels
- Ən aşağı: proqram dizaynı və implementasiya

Ətraf sahələrlə informasiya axını **iki tərəflidir**:

| Sahə | Arxitekturaya verir | Arxitekturadan alır |
| Layihə mühiti | Məhdudiyyətlər | **Texniki risklər** və planlama məlumatı |
| Requirements engineering | Funksional və non-functional tələblər | Tələblərin **həyata keçirilə bilməsi** və nəticələri haqqında rəy |
| Texniki infrastruktur və istismar | Serverlər, OS, dillər, istismar təşkilatı | Yeni infrastruktur tələbləri (məs. middleware). **İstismarla əlaqə çox vaxt unudulur**, bu da deploy zamanı böyük problemlərə səbəb olur |
| Detallı dizayn və proqramlaşdırma | İmplementasiya zamanı çıxan **gözlənilməz problemlər** | Spesifikasiyalar |

>> Vacib xəbərdarlıq
> İmplementasiya zamanı problem çıxır və developer arxitektə demədən "sadə həll" edirsə, bu bütün arxitekturanı **pozabilər**. Belə problemləri arxitektlə müzakirə edib birlikdə həll etmək lazımdır, lazım gələrsə arxitekturanı dəyişməklə.

### 2.4.4 Arxitektin vəzifələri və digər rollarla əlaqəsi (Side Note)

Bölmə Side Note-dur, amma **LG 1-4 və LG 1-5** (arxitektin vəzifələri və digər stakeholder-lərlə əlaqəsi) imtahan mövzusudur. Ona görə əsas fikirləri bil.

Arxitektin işi: funksional və qeyri-funksional tələblər və ətraf məhdudiyyətlər əsasında sistemin **blueprint**-ini (planını) hazırlamaq. Sonrakı implementasiya, saxlanma və genişləndirmə bu plana əsaslanır. Arxitektura təsviri iki rol oynayır:

### 1. Ünsiyyət və müzakirə platforması

- Requirements engineer-ə, müştəriyə, istifadəçiyə tələblərin **həyata keçirilə bilməsini** göstərir
- Tələbləri əlaqələndirir, **prioritetləşdirir**, ziddiyyətləri tapır
- Mövcud sistem və həlləri inteqrasiya yollarını müəyyən edir
- **Alternativ həlləri** hazırlayır və qiymətləndirir
- Layihə meneceri ilə **layihə və iterasiya planlamasında**, **risk analizində** və işin bölünməsində kömək edir

### 2. Dizayn və implementasiya planı

- Developer-lər üçün **mərkəzi əlaqə nöqtəsidir**
- Building block-ları, interface-ləri və qarşılıqlı əlaqə pattern-lərini müəyyən edir
- Yeni texnologiyaları və innovativ yanaşmaları developer-lərlə müzakirə edir
- **Proqramlaşdırma qaydalarını** (coding guidelines) hazırlayır, tətbiq edir, öyrədir, yoxlayır
- Prototiplərdə kömək edir, **reuse**-u sürətləndirir
- **Code review** edir
- Tester-lərə kömək edir; ideal halda arxitektura məqsədləri üçün test şərtləri və test case-lər müəyyən edir
- Arxitekturaya aid xəta hesabatları üçün əlaqə nöqtəsidir
- İstismar (operations), təhlükəsizlik ekspertləri kimi rollar üçün də əlaqə nöqtəsidir

### Arxitektin əlaqədə olduğu rollar (LG 1-5)

| Rol | Əlaqənin mahiyyəti |
| Requirements engineer / analyst | Tələblər, həyata keçirilə bilmə, ziddiyyətlər |
| Customer / user | Tələblər, prioritetlər, nəticələr |
| Product owner / product management | Məhsulun istiqaməti, prioritetlər |
| Project management | Planlama, risklər, işin bölünməsi |
| Enterprise architect | Şirkətin ümumi IT landşaftı, standartlar |
| Software / hardware developers | Dizayn, qaydalar, code review |
| QA and tester | Test strategiyası, arxitektura testləri |
| IT operations (data center) | Deploy, istismar, monitorinq (əsasən information systems üçün) |

!img assets/images/cpsa_f/02-15-architect-roles.webp | Şəkil 2.15. Arxitektin əlaqədə olduğu rollar (LG 1-5)


## 2.5 Öyrənmə məqsədləri: nəyi bacarmalısan

Kitabın 2.5 bölməsi kurrikulumdan öyrənmə məqsədlərini sadalayır. Aşağıda onların mənası, öz sözlərimlə:

| LG | Nəyi bacarmalısan |
| 1-1 Təriflər | Bir neçə tərifi müqayisə edib ortaq cəhətləri görmək. Arxitektura həll deyil, həllin dizaynı və təsviridir |
| 1-2 Məqsəd və faydalar | Arxitektura yaratmağı və saxlamağı dəstəkləyir, tələblərə çatmağa kömək edir, sistemi başa düşülən edir, mürəkkəbliyi azaldır, implementasiya və istismar qaydalarını verir |
| 1-3 Lifecycle | Arxitekturanın ümumi inkişafa necə uyğun gəldiyini, biznes və istismar prosesləri ilə əlaqəsini bilmək. Tələb, keyfiyyət məqsədi, texnologiya və ya mühit dəyişəndə arxitektura da dəyişə bilər |
| 1-4 Vəzifələr | Lazımi keyfiyyət və funksionallığa nail olmaq (layihə idarəsi ilə məsuliyyəti razılaşdırmaq). Qərarların **nəticələrini** stakeholder-lərə göstərmək və əsaslandırmaq. **İterasiyalara ehtiyacı** müstəqil görmək və feedback imkanı yaratmaq |
| 1-5 Digər rollar | Öz rolunu kontekstə uyğunlaşdırmaq: requirements, enterprise architecture, project management, product owner, QA, IT operations, development |
| 1-6 İnkişaf yanaşmaları | **İterativ** yanaşmanın arxitektura qərarlarına təsiri (risk və proqnozlaşdırma). Qeyri-müəyyənlik səbəbindən stakeholder-lərdən **sistemli feedback** almaq |
| 1-7 Qısa vs uzunmüddətli | Qısa və uzunmüddətli məqsədlər arasındakı **konfliktləri** izah etmək və hamı üçün qəbul olunan həll tapmaq |
| 1-8 Explicit vs implicit | Fərziyyələri **açıq** yazmaq, gizli fərziyyələrdən qaçmaq |
| 1-9 Böyük kontekst | Digər arxitektura səviyyələrini bilmək: infrastructure, hardware, software, enterprise IT, business process architecture |
| 1-10 Sistem növləri | Müxtəlif IT sistem növləri üçün tələb və yanaşmaların fərqini bilmək |

>> Praktiki tapşırıq (öz layihənlə)
> Audit proqramını götür və 10 dəqiqəyə bunları yaz: 1) sistem hansı kateqoriyadır (information system?) və niyə; 2) 3 əsas building block, hər birinin provided və required interface-i; 3) 2 gizli (implicit) fərziyyə və onları necə explicit edərdin; 4) bir qısamüddətli və bir uzunmüddətli məqsəd arasındakı konflikt.


## Fəsil 2 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| magic rectangle | sehrli düzbucaqlı | Time, effort, functionality, quality balansı |
| software-intensive system | proqram əsaslı sistem | Əsas vəzifələri proqram hissələri yerinə yetirən sistem |
| information / embedded / mobile system | informasiya / gömülü / mobil sistem | Üç əsas sistem kateqoriyası |
| software architecture | proqram arxitekturası | Əsas strukturlar, prinsiplər, qərarlar; "framework for change" |
| ISO/IEC/IEEE 42010 | arxitektura təsviri standartı | Stakeholder, concern, viewpoint, view modelini verir |
| building block | tikinti bloku | Statik strukturun əsas elementi, kodun abstraksiyası |
| component | komponent | Building block-un xüsusi forması |
| interface | interfeys | Dəqiq müəyyən edilmiş giriş nöqtəsi |
| provided interface | təqdim olunan interfeys | Blokun başqalarına verdiyi (export) |
| required interface | tələb olunan interfeys | Blokun işləmək üçün ehtiyac duyduğu (import) |
| contract | müqavilə | Provided interface-in zəmanəti, required-lər təmin olunduqda |
| encapsulation | inkapsulyasiya | Implementasiyanı interface arxasında gizlətmək |
| interchangeability | əvəzlənə bilmə | Eyni interface-li blokla dəyişmək imkanı |
| hierarchical (de)composition | iyerarxik bölmə | Blok alt bloklardan qurulur |
| configuration | konfiqurasiya | Blokların bir-birinə bağlanması |
| delegation | ötürmə | Xarici interface-in daxili bloka yönəldilməsi |
| black / gray / white box | qara / boz / ağ qutu | İstifadəçi / konfiqurasiya edən / implementasiya edən baxışı |
| information hiding | informasiyanın gizlədilməsi | Daxili detallar xaricə görünmür |
| placeholder (part) | yer tutucu | White box-da tipi olan blok instance yeri |
| standard / independent interface | standart / müstəqil interfeys | Üçüncü tərəf müəyyən edir / hər tərəf özü, arada adapter |
| adapter | adapter | Uyğunsuz interface-ləri birləşdirən blok |
| stakeholder | maraqlı tərəf | Sistemdə marağı olan şəxs və ya qrup |
| concern | maraq, narahatlıq | Stakeholder-in sistemlə bağlı marağı |
| architecture viewpoint | baxış nöqtəsi | View qurmaq üçün qaydalar və notasiya |
| architecture view | arxitektura görünüşü | Konkret stakeholder üçün arxitekturanın proyeksiyası |
| architecture rationale | qərarın əsaslandırılması | Qərarın niyə verildiyi |
| architectural level | arxitektura səviyyəsi | Bir neçə view-u birləşdirən təsvir hissəsi |
| architectural style | arxitektura üslubu | Sistemin mərkəzi metaforası |
| A-architecture / T-architecture | tətbiq / texniki arxitektura | Biznes məntiqi / cross-cutting texniki həllər; qarışdırılmamalıdır |
| cross-cutting concern | kəsişən məsələ | Bir çox bloka aid texniki mövzu (logging, security) |
| explicit / implicit assumption | açıq / gizli fərziyyə | Gizlini açıq etmək arxitektin işidir |
| ISO 25010 | keyfiyyət modeli | 8 əsas keyfiyyət xüsusiyyəti |
| FURPS | keyfiyyət siyahısı | Functionality, Usability, Reliability, Performance, Supportability |
| Twin Peaks Model | ikiqat zirvə modeli | Tələblər və arxitektura iterativ, paralel inkişaf edir |
| blueprint | tikinti planı | Arxitekturanın implementasiya üçün planı |

## İmtahan üçün vacib

>> Fəsil 2: təkrar üçün qısa siyahı
> - **Hər sistemin arxitekturası var**: ya explicit (dizayn edilmiş), ya implicit (özbaşına yaranmış).
> - Vahid tərif yoxdur (SEI 150+ tərif toplayıb), amma konsensus var: **elementlər, əlaqələr, ətraf mühit, dizayn və təkamül prinsipləri** (ISO/IEC/IEEE 42010).
> - Arxitektura **həll deyil**, həllin dizaynı və təsviridir. Detallı dizayn deyil.
> - Arxitekturanın iki aspekti: **konstruktiv** (struktur) və **prosedur** (qaydalar, lifecycle).
> - Arxitektura məqsədləri layihədən **uzunmüddətli** ola bilər; qısa və uzunmüddətli məqsədlər arasında konflikt olur.
> - Arxitektura **kritik ("daşıyıcı") elementləri** müəyyən edir; onlara toxunan dəyişikliklər bahalı və proqnozlaşdırılmazdır.
> - Building block-un 3 xüsusiyyəti: **provided/required interfaces**, **encapsulation və interchangeability**, **configuration və hierarchical (de)composition**.
> - Bloku əvəz edəndə **required interface-ləri də** nəzərə al.
> - Interface = dəqiq giriş nöqtəsi: syntax-dan əlavə **davranış, xəta davranışı, non-functional xüsusiyyətlər, protokol, semantika**. Tam təsvir adətən mümkün deyil.
> - Black box = istifadəçi (component diagram); gray box = konfiqurasiya edən (deployment diagram); white box = implementasiya edən (composite structure diagram).
> - Interface-i kim müəyyən edir: standard, provided, required (framework-lərdə), independent (adapter lazımdır, ən çox decoupling, amma əlavə səy).
> - 42010: stakeholder → **concern** → **viewpoint** (qaydalar) → **view** (konkret təsvir) → model. Rationale qərarları əsaslandırır.
> - View = arxitekturanın stakeholder-ə uyğun proyeksiyası; **mürəkkəbliyi azaldır**.
> - Təsvir iki ölçüdə: **perspektiv** (funksional/texniki) və **abstraksiya dərəcəsi**.
> - 4 səviyyə: architectural style, technical infrastructure, functional (A) və technical (T) architecture. **A və T qarışdırılmamalıdır** (Siedersleben).
> - 4 ətraf sahə: project management, requirements engineering/product management, execution platform/operations, tools/development. Hər əlaqə **iki tərəflidir**.
> - Arxitekturanın keyfiyyəti **kontekstdən asılıdır** və subyektivdir; ISO 25010 və FURPS tamlıq yoxlaması üçündür.
> - **Implicit fərziyyələri explicit et** (məs. şirkət standartı olan DBMS).
> - **Twin Peaks**: tələblər və arxitektura iterativ, birlikdə inkişaf edir.
> - Dizaynın **4 bərabər fəaliyyəti**: tələb/məhdudiyyət analizi; view və texniki konseplərin dizaynı; qərarların qiymətləndirilməsi; implementasiyanın müşayiəti. Ardıcıllıq sabit deyil.
> - Sistem kateqoriyaları: information (layers, transactions), embedded (zəif bağlı proseslər, scheduling), mobile (offline, shared memory, UI-resurs balansı).
> - Arxitekt: tələbləri prioritetləşdirir, alternativlər hazırlayır, layihə planlamasına və riskə kömək edir, coding guidelines və code review edir, tester və operations ilə işləyir.
