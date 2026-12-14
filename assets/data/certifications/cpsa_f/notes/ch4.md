# Fəsil 4: Arxitekturanın təsviri və ünsiyyəti (Description and Communication)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> Bu fəsil nə haqqındadır
> Arxitektin ən vacib işlərindən biri arxitekturanı **sənədləşdirmək** (description, documentation) və onu stakeholder-lərə **çatdırmaqdır** (communication). Yazılı sənəd və şifahi ünsiyyət bir-birini tamamlayır: arxitekt nəyi yazmalı olduğunu çox vaxt söhbətlərdən öyrənir, yazdığını isə sonra yenə söhbətlə izah edir.
> Fəsil əsasən Fəsil 2-dəki **A-architecture** (funksional/biznes səviyyəsi) və **T-architecture** (texniki səviyyə) üzərində qurulub. Burada "arxitektura" deyəndə həmişə software arxitekturası nəzərdə tutulur.

Fəslin əsas mövzuları:

- iSAQB-nin müəyyən etdiyi **view-lar** (görünüşlər) və onların məzmunu
- Şablona (template) əsaslanan, **vahid strukturlu** sənədləşmə
- **Cross-cutting** (kəsişən) texniki konseptlər
- Arxitektura üçün **sənəd növləri** (ADR daxil)
- Sənədləşmənin **best practice** qaydaları
- Alternativ **arxitektura framework-ları** (4+1, SAGA və s.)

## 4.1 iSAQB kurrikulumu ilə əlaqə

Kurrikulumda bu mövzu "Specification and communication of software architectures" bölməsidir. Öyrənmə məqsədləri (learning goals):

| LG | Mövzu | Bu qeydlərdə |
| LG 3-1 | Texniki sənədləşmənin tələblərini izah etmək və nəzərə almaq | 4.3.3, 4.7 |
| LG 3-2 | Arxitekturanı təsvir etmək və çatdırmaq | Bütün fəsil, xüsusən 4.6, 4.7 |
| LG 3-3 | Notasiya və modellərdən istifadə (UML və alternativləri) | 4.3.2, 4.3.6 |
| LG 3-4 | Arxitektura view-larını izah etmək və istifadə etmək | 4.3.1–4.3.9 |
| LG 3-5 | Sistemin context view-u | 4.3.4 |
| LG 3-6 | Cross-cutting konseptləri sənədləşdirmək | 4.4 |
| LG 3-7 | Interface-ləri təsvir etmək | 4.6.9, 4.6.10 |
| LG 3-8 | Arxitektura qərarlarını izah etmək və sənədləşdirmək (ADR) | 4.6.7, 4.7.5 |
| LG 3-9 | Sənədləşmə üçün əlavə resurs və alətlər (framework-lar) | 4.8 |

## 4.2 CoCoME nümunəsi

Fəsil boyu bir nümunə istifadə olunur: **CoCoME** (Common Component Modeling Example). Bu, komponent əsaslı arxitektura yanaşmalarını müqayisə etmək üçün hazırlanmış "benchmark" tətbiqdir. Açıq implementasiyası və UML ilə təsviri var; 15-dən çox qrup eyni sistemi öz yanaşması ilə təsvir edib.

İmtahanda CoCoME-nin detallarını bilmək lazım deyil. Sadəcə nümunələri başa düşmək üçün onun nə olduğunu bil:

- **Nə edir:** supermarket şəbəkəsi üçün sistem. Bir tərəfdə **kassa** (checkout) işi, digər tərəfdə **anbar/mal idarəsi**.
- **Use case-lər:** satış prosesi (ProcessSale), kassanın avtomatik "ekspress kassa" rejiminə keçməsi (son 60 dəqiqədə satışların yarıdan çoxu 8-dən az məhsul və nağd ödənişdirsə), məhsul sifarişi, gələn malın qəbulu, anbar hesabatı, çatdırılma hesabatı, qiymət dəyişmək, mağazalar arasında mal mübadiləsi təklifi.
- **3 səviyyəli struktur:** kassa (Cash Desk) → mağaza (Store) → şəbəkə (Enterprise).
-- Kassaya printer, kart oxuyucu, pul qutusu, barkod skaneri, ekspress lampası qoşulur; kart ödənişi üçün bankla interface var.
-- Bütün kassalar mağaza serverinə, mağaza serverləri şirkətin mərkəzi serverinə qoşulur.
- **Vacib keyfiyyət tələbi:** əlaqə kəsiləndə kassa işləməyə davam etməlidir. Ona görə kassa məhsul və qiymətlərin **lokal surətini** saxlayır, satış datasını müvəqqəti yığır və müəyyən vaxtlarda serverlə **sinxronlaşır**. Mağaza da şirkət serveri olmadan muxtar işləyə bilməlidir.

>> Sənin dünyandan analoq
> Bu, "offline-first" POS sistemidir: lokal SQLite/LocalDB keşi, növbədə saxlanan satışlar və bağlantı bərpa olanda background sync (məsələn, .NET Worker Service + outbox cədvəli).


## 4.3 View-lar və şablonlar (Views and templates)

**Architecture view** sistemin müəyyən bir baxış bucağından (viewpoint) təsviridir. View həmin baxış üçün vacib olanı önə çıxarır, vacib olmayan detalları isə abstraksiya ilə gizlədir. Yəni bir şəkil hamı üçün deyil: əməliyyat komandası serverləri görmək istəyir, developer isə modulları və interface-ləri.

### 4.3.1 iSAQB-nin 4 əsas view-u

iSAQB kurrikulumu praktikada sübut olunmuş **dörd view** götürür. Bunlar **arc42** şablonuna əsaslanır, arc42 isə öz növbəsində Kruchten-in **4+1** modelindən törəyib.

| View | Nə göstərir | Əsas kimin üçün | Tipik diaqram |
| **Context view** (kontekst görünüşü) | Sistem **qara qutu** kimi; ətrafdakı xarici sistemlər, istifadəçilər və onlarla interface-lər | Demək olar ki, hamı: PM, analitiklər, developer, tester, əməliyyat | UML component / composite structure, actor; texniki kontekstdə node |
| **Building block view** (komponentlər görünüşü) | **Statik struktur**: sistemin hansı building block-lardan ibarət olduğu və onların əlaqələri | Arxitekt, developer, tester, QA, maintenance | UML component, package, (yuxarı səviyyəli) class diaqramı |
| **Runtime view** (icra zamanı görünüşü) | **Dinamika**: building block-ların (instance-larının) işləyərkən necə qarşılıqlı əlaqədə olduğu | Developer, tester, operator, sistem arxitekti | UML sequence, activity, communication |
| **Deployment view** (infrastruktur görünüşü) | Proqram artefaktlarının **hardware/infrastruktura** yerləşdirilməsi: serverlər, şəbəkə, node-lar | Operatorlar (ən vacib), arxitektlər, developer-lər | UML deployment diaqramı |

Bu dörd view çox vaxt kifayət edir. Lazım olanda **xüsusi view-lar** əlavə edilə bilər:

- **Data view:** verilənlər bazasının strukturu, məsələn **ER modeli** ilə.
- **"Big Picture":** menecment üçün yüksək səviyyəli mənzərə (məsələn, büdcə təsdiqi üçün).
- **Mask (screen) view:** ekran maketləri, veb səhifələrin ardıcıllığı.

Hər əlavə view-un **yaradılma və saxlanma xərci** var, ümumi sənədləşmə həcmi böyüyür və yeni simvolları izah etmək lazım ola bilər. Hər view növü bir neçə dəfə də ola bilər (sistemin ayrı hissələri üçün). Nə qədər view yazacağını **stakeholder-lər**, sistemin **kritikliyi** və hissələrin **mürəkkəbliyi** müəyyən edir.

!img assets/images/cpsa_f/04-01-four-views.webp | Şəkil 4.1. iSAQB-nin 4 əsas view-u. Qeyd: runtime view building block-ları "dəqiqləşdirmir", onların ssenaridə birgə işini göstərir

### 4.3.2 UML: view-larda notasiya aləti

UML (Unified Modeling Language) 1997-də **OMG** (Object Management Group) tərəfindən standartlaşdırılıb və praktikada çox yayılıb, ona görə oxucuların onu tanıması ehtimalı böyükdür. Amma həmişə yoxla: auditoriya UML-i həqiqətən bilirmi?

**UML 2.3-də 14 diaqram növü var: 7 struktur (structure) + 7 davranış (behavior).**

| Struktur diaqramları (statik) | Davranış diaqramları (dinamik) |
| **Class diagram** | **Activity diagram** |
| Composite structure diagram | Use case diagram |
| **Component diagram** | Interaction overview diagram |
| **Deployment diagram** (infrastruktur diaqramı) | **Communication diagram** |
| Object diagram | **Sequence diagram** |
| **Package diagram** | Timing diagram |
| Profile diagram | State machine diagram |

Qalın yazılanlar arxitektura view-larında ən çox işlədilənlərdir. Kitab dördünü ayrıca xatırladır:

- **Class diagram:** class-ların statik strukturu və əlaqələri. Əlaqə növləri: **association** (sadə əlaqə), **aggregation** (bütöv–hissə, whole-part), **generalization/specialization** (irsiyyət). Kardinallıq: 1:1, 1:n, m:n. C#-da: `class Order` ilə `List<OrderLine>` arasında whole-part, `PremiumCustomer : Customer` isə generalization.
- **Component diagram:** sistemin building block-larının ümumi mənzərəsi. Komponentlər bir-birinə **aydın müəyyən olunmuş interface-lər** vasitəsilə qoşulur (provided interface = verdiyi, required/used interface = istifadə etdiyi).
- **Activity diagram:** sistem elementləri daxilindəki ardıcıllıqlar: alqoritmlər, data flow, control flow. Başlanğıc nöqtəsi, son nöqtə, addımlar və şaxələnmə (branching) olur.
- **Sequence diagram:** building block **instance-ları** arasında mesaj mübadiləsi. Diaqram böyüməsin deyə iç-içə (nested) diaqramlara istinad etmək olar.

>> UML universal həll deyil
> - UML-i dogma kimi qəbul etmə. Auditoriyaya daha yaxşı kömək edirsə, başqa diaqramlar da işlət.
> - Qeyri-rəsmi **"boxes and arrows"** (qutular və oxlar) çox yayılıb. Belə diaqramlarda **simvolların mənasını izah et** (legend).
> - Menecment üçün: PowerPoint slaydları, Visio şəbəkə simvolları, proses axını üçün **EPC** (Event-driven Process Chain) diaqramları.
> - Verilənlər bazası üçün **ER diaqramı**, əməliyyat/administrasiya üçün **şəbəkə simvolları** çox vaxt daha uyğundur.

!img assets/images/cpsa_f/04-02-uml-class-relations.webp | Şəkil 4.2. UML class diaqramında əlaqə növləri

!img assets/images/cpsa_f/04-03-uml-component.webp | Şəkil 4.3. UML component diaqramı: provided və required interface-lər, port

!img assets/images/cpsa_f/04-04-uml-sequence.webp | Şəkil 4.4. UML sequence diaqramı. Qeyd: düzgün variantda charge() çağırışı alt fragmentindən əvvəl olmalıdır

!img assets/images/cpsa_f/04-05-uml-activity.webp | Şəkil 4.5. UML activity diaqramı: qərar, fork və join

### 4.3.3 View təsvirinin strukturu (şablon) və nümunə

View-ları **standart strukturla** təsvir etmək oxucuya tanışlıq verir: hər dəfə eyni yerdə eyni şeyi tapır. Şablonlar **arc42**-də və **4+1** kimi yanaşmalarda var. Təsviri hədəf qrupa uyğunlaşdır: stakeholder-lərdən soruş, öz işləri üçün nəyin təsvir olunmasına ehtiyac var.

İki vacib prinsip:

- **"Mümkün qədər az formalizm, lazım olduğu qədər çox."** Layihə hər kiçik detal yazılmadığı üçün gecikməməlidir. Arxitekt dogmatik olmamalıdır.
- Sənədləşmənin həcmini **risk** və **mürəkkəblik** müəyyən edir: risk böyükdürsə, building block daha ətraflı təsvir olunur; risk idarə olunandırsa, bəzi detallar buraxıla bilər.

**View təsviri üçün nümunə bölmələr:**

| Bölmə | Nə yazılır |
| 1. **Brief description** (qısa təsvir) | Bu view-da nə göstərildiyinin qısa mətn xülasəsi |
| 2. **Diagrams** (diaqramlar) | View-un qrafik təsviri |
| 3. **Element catalog** (element kataloqu) | Diaqramdakı elementlərin mətn və ya cədvəl siyahısı: elementlər və xüsusiyyətləri, əlaqələr, interface-lər, elementin davranışı. Çox böyükdürsə, hər diaqram üçün ayrıca lokal kataloq |
| 4. **Variability** (dəyişkənlik) | Tələblərdə, arxitekturada, xarici sistemlərdə, infrastrukturda nə dəyişə bilər; konfiqurasiya, quraşdırma, işləmə parametrləri; riayət olunacaq texnoloji standartlar |
| 5. **Background information** (arxa plan məlumatı) | Seçilmiş strukturun və alternativin əsaslandırılması, analiz nəticələri, fərziyyələr (assumptions), əlaqəli view-lara istinadlar, mənbələr və ya nümunə kod |

Variability daxilində iki anlayışı ayırmaq faydalıdır:

- **Changeability** (dəyişdirilə bilmə): mövcud sistemdə əvvəlcədən görünən dəyişiklik. Kitab nümunəsi JDBC drayverini dəyişməkdir; .NET-də bu, EF Core provider-ini SQL Server-dən PostgreSQL-ə dəyişmək kimidir.
- **Flexibility** (çeviklik): sistemi **genişləndirmək** qabiliyyəti, məsələn eyni backend-ə müxtəlif növ GUI-lər (web, mobil, desktop) qoşmaq.

### CoCoME nümunəsi: building block view-dan çıxarış

Kitab yuxarıdakı şablonu CoCoME üzərində göstərir (öz sözlərimlə):

- **Qısa təsvir:** ən yuxarı səviyyə. Kök komponent **TradingSystem**, içində iki hissə: **Inventory** (anbar idarəsi, informasiya sistemi) və **CashDeskLine** (kassalar, embedded sistem). Diaqram UML composite structure diaqramıdır.
- **Element kataloqu:** hər element üçün ad, tip (UML component, part, interface) və qısa təsvir. Məsələn, **CashDeskConnectorIf** interface-i vasitəsilə Inventory ilə CashDeskLine danışır: barkod verilir, məhsulun adı və qiyməti qaytarılır.
- **Variability:** kassa sistemləri müxtəlif quraşdırmalar üçün konfiqurasiya oluna bilər.
- **Arxa plan:** prototiplər **barkod skanerinin** xəta mənbəyi ola biləcəyini göstərib, ona görə orada xüsusi testlər və **fault tolerance** tədbirləri lazımdır; bəzi suallar stakeholder-lərlə hələ aydınlaşdırılmalıdır; fərziyyə: digər building block-lardan xüsusi risk gözlənilmir; istinad: dəqiqləşdirilmiş building block view, runtime və deployment view-ları.

Kiçik terminoloji qeyd: UML-də formal olaraq komponentin içindəki hissələrə **part** deyilir; kitab sadəlik üçün onları da "component" adlandırır.

>> Öz layihən üçün element kataloqu nümunəsi
> - **OrderService** · UML component · Sifarişin yaradılması və statusu; `IOrderService` interface-ini təqdim edir, `IPaymentGateway`-dən istifadə edir.
> - **IPaymentGateway** · interface · Ödənişi xarici provayderə ötürür; asinxron, idempotency açarı ilə.
> - Variability: ödəniş provayderi dəyişə bilər (changeability). Arxa plan: niyə mesaj növbəsi seçildi, hansı alternativ rədd edildi.


## 4.3.4 Context view (kontekst diaqramı)

!img assets/images/cpsa_f/04-06-context-view.webp | Şəkil 4.6. Context view: sistem qara qutu kimi və xarici tərəflər

### Məzmun

Context view **tələblər** ilə **arxitektura** arasında vacib körpüdür. O, sistemin **ətrafını** və bu ətrafla əlaqələri göstərir. Hamı üçün sistemə "giriş nöqtəsi" və "xəritə" rolunu oynayır. Əsas diqqət **qonşu sistemlərlə interface-lərdədir**. Interface-lərin funksional, texniki və təşkilati detalları üçün ayrıca **interface konseptinə** istinad edilir.

Context view-da olmalı elementlər:

- **Xarici aktorlar:** qonşu sistemlər və istifadəçilər
- **Hazırlanan sistemin özü** (qara qutu kimi)
- **Bütün xarici interface-lər**, o cümlədən:
-- interface-in növü (online, batch, fayl, USB və s.), ötürülən data və resurslar, istifadə olunan servislər
-- kommunikasiya **protokolları**
-- kommunikasiya **nümunələri** (sinxron, asinxron)

Beləliklə context view sistemin **sərhədini** (scope) müəyyən edir: nə bizim sistemin içindədir, nə kənardadır.

### Stakeholder-lər

Qonşu sistemlərlə interface-lər layihənin ən kritik hissələrindəndir, ona görə context view-u çox adam oxuyur: layihə rəhbərliyi, requirements və sistem analitikləri və domen ekspertləri (input verənlər kimi), dizayn və development, testerlər, sonrakı administrasiya və əməliyyat (operations), controlling (xərclərin cost center-lərə bölünməsi), satış və marketinq (məhsul olduqda) və təşkilatdan asılı olaraq digərləri.

### Notasiya

Context view adətən iki şeylə təsvir olunur: **context diaqramı** və **qonşu sistemlərin interface-ləri ilə siyahısı** (cədvəl).

| Anlayış | İzah |
| **Functional (business) context** | Sistemi funksional baxımdan digər sistemlərdən ayırır: kim hansı datanı göndərir, alır. Statik və ya dinamik ola bilər |
| **Technical context** | Sistemin mövcud və ya gələcək infrastruktura texniki inteqrasiyası: kanallar, protokollar, node-lar, şəbəkə |
| Statik funksional view | Arxitektura, dizayn və development üçün daha uyğundur (kitab bunu əsas götürür) |
| Dinamik funksional view | Test və əməliyyat üçün daha uyğundur |

Diqqət: interface-in **bütün vacib aspektləri** yazılmalıdır: nə ötürülür, hansı formatda, hansı mühitlə. Məsələn, UML use case diaqramı interface-in yalnız bir hissəsini göstərir, bu kifayət deyil.

Notasiya seçimi:

- Funksional context üçün: **UML component** və **composite structure** diaqramları. Sistem **"mərkəzdə qara qutu"** kimi, aydın interface-lərlə.
- Texniki context üçün: UML component-lərə **UML node** əlavə edilir; bəzən package simvolları; çox vaxt Visio-dakı kimi qeyri-UML şəbəkə simvolları; həmçinin PowerPoint tipli "boxes and arrows".
- Əsas meyar: təsvir **əsas stakeholder-lərlə ünsiyyət** üçün uyğun olmalıdır.
- Context view building block, runtime və deployment view-ların **abstrakt** halıdır, ona görə onların notasiyası da kontekstdə istifadə oluna bilər.

**Context view-un tipik elementləri:**

| Element | Rolu |
| UML component / part | Ən vacib simvol: aydın (xaricə görünən) interface-i olan yuxarı səviyyəli building block |
| UML node | Texniki deployment və ya infrastruktur kontekstini göstərmək üçün (əlavə olaraq) |
| UML actor | Sistemin vacib istifadəçi rolları ilə əlaqəsi |
| Xarici interface-lər (dependency) | Xarici sistemlər və stakeholder-lərlə data və ya control flow. Lazım olduqda interface növü, protokol, kommunikasiya nümunəsi, ötürülən obyekt tipi yazılır. **Hər interface-in mənalı adı olmalıdır** |
| Legend / şərhlər | Diaqramda mətn izahları |

### CoCoME-dən nümunələr (sözlə)

- **Bir kassanın konteksti:** mərkəzdə Cash Desk PC; ona bank, barkod skaneri, kart oxuyucu, pul qutusu, printer və ekran qoşulub. Sadə simvol və xətlərdən ibarət qeyri-UML diaqram.
- **Mağaza daxilində kassa:** CashDeskLine komponenti mağazadakı bütün kassaları saxlayır; kassalar StoreServer-ə qoşulur, StoreServer-ə isə StoreClient müraciət edir.
- **Şirkət daxilində mağazalar:** bir neçə Store komponenti EnterpriseServer-ə qoşulur, ona EnterpriseClient müraciət edir.

Diqqət et: eyni sistem üçün kontekst müxtəlif səviyyələrdə (kassa, mağaza, şirkət) çəkilə bilər.

>> Nümunə: onlayn mağazanın context view-u
> `Müştəri (browser) -> [ OnlineShop ] -> Ödəniş provayderi, Kuryer API, ERP (1C/Logo), E-poçt servisi`
> - Sistem ortada qara qutudur; içində nə olduğu göstərilmir.
> - Hər ox üçün cədvəl: ad (məs. "Sifarişi ERP-yə ötür"), növ (REST, batch fayl, mesaj növbəsi), format (JSON, XML, CSV), sinxron/asinxron, protokol (HTTPS, SFTP, AMQP).
> - Texniki kontekstdə əlavə olaraq: Azure App Service, Azure SQL, Service Bus, firewall və VPN əlaqəsi.

## 4.3.5 Building block view (komponentlər görünüşü)

### Məzmun

Building block view sistemin **statik strukturunu** göstərir: hansı building block-lar var və onlar bir-biri ilə necə əlaqəlidir. Development zamanı bu view **istənilən** (hədəf) strukturu, sistem istismara verildikdən sonra isə **real** strukturu əks etdirməlidir.

**Building block** mənbə kodun abstraksiyası olan bütün proqram və implementasiya artefaktlarıdır. Ən yuxarıda subsistemlər və ya paketlər olur. Building block-lar özləri başqa building block-lardan ibarət ola bilər.

Hər building block üçün ən azı:

- **Ad** (name)
- **Məsuliyyət / məqsəd** (responsibility)
- **Interface**
- **İmplementasiyaya istinad** (kod harada)
- İstəyə görə: əlaqəli tələblər, açıq məsələlər (open issues)

Yanaşma: adətən **top-down** — context view-dan başlayıb içəri parçalamaq. Mövcud sistemləri inteqrasiya etmək lazımdırsa, **bottom-up** abstraksiya ilə birləşdirilir (məsələn, SOA-da baza servislərini abstraksiya etmək).

### Stakeholder-lər

- Arxitektura, dizayn, development və testlə məşğul olan bütün layihə əməkdaşları
- Quality assurance (layihəyə birbaşa bağlı deyilsə)
- Layihə rəhbərliyi (iş və fəaliyyət planlarını qurmaq üçün)
- Layihədən sonra proqramı **saxlayan** (maintenance) əməkdaşlar

### Notasiya

**"Az olan çoxdur"** (less is more). Çox vaxt aşağıdakı elementlər bütöv sistemi göstərmək üçün kifayətdir:

| Element | Rolu |
| **UML component** (interface-lərlə) | Ən əlverişli element, xüsusən xarici interface-lər vacib olanda |
| **UML package** | Digər elementlərin məntiqi qruplaşdırılması; komponentlərlə birlikdə yuxarı səviyyə elementi |
| **UML class** | Building block kimi istifadə oluna bilər, amma əsasən **refinement** (dəqiqləşdirmə) addımlarında |
| UML relationships | Component, package və class-lar arasında əlaqələr |
| Legend / şərhlər | Mətn izahları |

### CoCoME-dən nümunələr (sözlə)

- **Inventory::GUI dəqiqləşdirməsi:** GUI komponentinin içində **Reporting** (ReportingIf interface-i ilə hesabat və statistika) və **Store** (StoreIf ilə, məsələn sifariş vermək üçün) hissələri var.
- **Inventory white box kimi:** içində GUI, **Application**, **Data** və **Database** komponentləri; aralarında ReportingIf, StoreQueryIf, PersistenceIf kimi interface-lər; Database-ə JDBC ilə gedilir; çoxlu transfer obyektləri (ProductTO, OrderTO, ReportTO və s.) və domen class-ları (Product, StockItem, OrderEntry).

>> .NET-də building block view necə görünür
> - Yuxarı səviyyə: `Shop.Web`, `Shop.Application`, `Shop.Domain`, `Shop.Infrastructure` layihələri (komponentlər) və onların istiqamətli asılılıqları.
> - Hər komponent üçün: məsuliyyət, təqdim etdiyi interface-lər (məs. `IOrderService`), istifadə etdiyi interface-lər (məs. `IOrderRepository`), kodun yeri (solution içində qovluq).
> - Növbəti səviyyədə: `Shop.Application` white box kimi açılır: Orders, Catalog, Payments modulları.


## 4.3.6 Runtime view (icra zamanı görünüşü)

!img assets/images/cpsa_f/04-08-runtime-view.webp | Şəkil 4.7. Runtime view: checkout ssenarisi

### Məzmun

Runtime view sistemin elementlərinin (dəqiq desək, building block **instance-larının**) **işləyərkən** necə qarşılıqlı əlaqədə olduğunu göstərir. Sistemin **başladılması**, runtime konfiqurasiyası və administrasiya kimi aspektlər də burada görünür.

Runtime view adətən **bütün sistemi** təsvir etmir: yalnız **vacib** ssenariləri və ümumi təsəvvür verən nümunələri göstərir.

İstisna: **MDSD** (model-driven software development). UML diaqramlarından dinamik hissələr daxil olmaqla kod generasiya edirsənsə, diaqramlar sistemi tam və dəqiq təsvir etməlidir.

### Stakeholder-lər

- Sistemin **operatorları**
- Sistem arxitektləri
- Dizayn, development və testlə məşğul olan layihə əməkdaşları
- Quality assurance

### Notasiya

Runtime view-u təsvir etməyin bir neçə yolu var, hər birinin üstünlüyü var:

- **UML activity, communication və sequence** diaqramları. (UML 2-dən sonra köhnə "collaboration diagram"-ın adı **communication diagram** olub.)
- Klassik **flow diagram**-lar (auditoriya yaxşı başa düşürsə)
- Əsaslı hallarda **(pseudo)kod** parçaları
- **Nömrələnmiş siyahı** şəklində sözlü təsvir: qısa və aydın olmalı, hər addımın **hansı building block** tərəfindən icra olunduğu bəlli olmalıdır
- Biznes prosesləri üçün **BPMN** (Business Process Model and Notation)
- Bəzən statik modellər də (məs. konkret obyekt instance-larını göstərmək üçün UML **object diagram**), amma arxitektura səviyyəsində adətən lazım olmur

**UML sequence diaqramının əsas elementləri:**

| Element | Mənası |
| Obyekt / kommunikasiya tərəfi | Yuxarıda üfüqi düzbucaqlılar: komponent, class və s. |
| Lifeline (həyat xətti) | Aşağı gedən qırıq şaquli xətt və üzərində aktivlik düzbucaqlıları |
| Oxlar | Çağırışlar və mesajlar; sinxron və asinxron çağırışlar fərqli oxlarla |
| Diaqram istinadları | Mürəkkəb proseslərdə başqa diaqrama istinad (nested) |
| Loop / condition | Dövrlər və şərtlər; əsasən dəqiqləşdirmə səviyyəsində |
| Legend / şərhlər | Mətn izahları |

UML 2-də element sayı çox artıb, amma burada da qayda eynidir: **mümkün qədər az element**.

**CoCoME nümunəsi: "anbar qalığı hesabatı" ssenarisi (nömrələnmiş siyahı kimi):**

- 1. StoreManager GUI::Reporting-də mağaza ID-sini daxil edir və "Create Report" seçir.
- 2. GUI::Reporting → Application::Reporting: `getStockReport(store)`.
- 3. Application::Reporting nəticə üçün ReportTO yaradır, Data::Persistence-dən transaction alır və başladır.
- 4. Data::Store-dan mağazanı, sonra bütün stock item-ləri sorğulayır; dövrdə hesabat mətnini doldurur.
- 5. Transaction commit olunur, ReportTO GUI-yə qaytarılır və menecerə göstərilir.

Gördüyün kimi bu siyahı runtime view üçün tam qəbul olunan bir notasiyadır: hər addımda kim nə edir aydındır.

**Sequence vs communication diaqramı:**

| | Sequence diagram | Communication diagram |
| Düzülüş | Sərt, cədvəl kimi: soldan sağa tərəflər, yuxarıdan aşağı zaman | Tərəflər sərbəst yerləşdirilir (məs. building block view-dakı düzülüşə uyğun) |
| Ardıcıllıq | Şaquli mövqedən görünür | Mesajlar **nömrələnir** (1, 2, 3...) |
| Güclü tərəfi | Zaman ardıcıllığı çox aydındır | Struktur əlaqələri daha yaxşı görünür |
| Zəif tərəfi | Çox tərəf olanda enə böyüyür | Çox mesaj olanda tez qarışıq olur |

>> .NET nümunəsi: "Sifariş ver" runtime ssenarisi
> - 1. `OrdersController` POST sorğusunu alır və `PlaceOrderCommand` göndərir (MediatR).
> - 2. `PlaceOrderHandler` stoku `IInventoryService` vasitəsilə yoxlayır.
> - 3. Handler sifarişi `IOrderRepository` ilə yazır və outbox-a `OrderPlaced` hadisəsi əlavə edir (bir transaction).
> - 4. Background worker hadisəni Service Bus-a **asinxron** göndərir; ödəniş servisi onu emal edir.

## 4.3.7 Deployment view (infrastruktur görünüşü)

!img assets/images/cpsa_f/04-09-deployment-view-azure.webp | Şəkil 4.8. Deployment view: Azure nümunəsi

### Məzmun

Deployment view (infrastructure view) sistemin işlədiyi **texniki mühiti** təsvir edir və sistemin **istismarına və quraşdırılmasına** kömək edir.

- Building block view-dakı komponentlər deployment view-da **node-ların içinə** yerləşdirilir.
- Node-lar: kompüter, server, cihaz, verilənlər bazası sistemi, konteyner, əməliyyat sistemi, application server və s.
- **Artefaktlar** (iş nəticələri: icra faylları, kitabxanalar, skriptlər, arxivlər; Java-da .jar/.war/.ear, .NET-də .dll/.exe, NuGet paketi, container image) öz icra node-larına təyin olunur. Təyinat **1:1** və ya **m:n** ola bilər.
- Faydalı əlavə: sistemin **reallığa** bağlanması, məsələn build və deploy skriptlərinə istinadlar (bax 4.5).

### Stakeholder-lər

- Sistemin **operatorları** (ən vacib hədəf qrup)
- Sistem və software arxitektləri
- Developer-lər (proqramın hansı mühit və şəbəkədə, paylanmış halda necə işləyəcəyini bilmək üçün)

### Notasiya

Mərkəzdə **UML deployment diaqramı** dayanır. Burada da "az olan çoxdur".

| Element | Rolu |
| **UML node** | Mərkəzi element; digər building block-lar onun üzərində və ya içində işləyir |
| Channel / communication path | Node-lar arasında əlaqə, adi UML association kimi. Detal yazmaq olar: "1 Gbit/s Ethernet", "HTTPS", "RS-232" |
| UML component | Node üzərində yerləşdirilir (məs. "bu komponent Linux üzərində application server-də işləyir") |
| UML package | Node-a yerləşdirilən building block qrupları (məs. Java EE .ear paketi) |
| UML dependency | Node-lar arasında əlaqələri göstərmək üçün |
| Legend / şərhlər | Mətn izahları |

Visio-dakı kimi **şəbəkə simvolları** (server, mainframe, DB, PC və s.) yalnız müəyyən auditoriya üçün (məs. şəbəkə administratorları) **əlavə** kimi, faydalı olduğuna əmin olanda işlədilir. Təmiz UML-də onların əvəzinə node və komponent **stereotipləri** istifadə oluna bilər.

### Nümunələr (sözlə)

- **Kiçik web shop:** iki node. Biri müştəri PC-si (Windows, JRE, ən azı 3 GB RAM, üzərində iki .jar artefaktı), digəri ShopServer (Solaris, 8 GB RAM, 1 TB disk, DB2 verilənlər bazası). Aralarında TCP/IP əlaqəsi. Bu "zənginləşdirilmiş", yarı-formal deployment diaqramıdır.
- **Tam CoCoME:** CashDeskPC node-u (CashDesk proqramı və periferiya ilə RS-232 vasitəsilə danışan CashDeskChannel), bankla Java RMI; StoreServer node-u (Coordinator, kommunikasiya kanalı, Application, Data); bir StoreServer-ə çoxlu kassa və çoxlu StoreClient (RMI ilə); EnterpriseServer-ə çoxlu StoreServer JDBC ilə qoşulur; EnterpriseClient-lər RMI ilə.

>> Azure nümunəsi
> - Node-lar: Azure App Service (Linux, .NET 8), Azure SQL Database, Azure Service Bus, Azure Front Door.
> - Artefaktlar: `Shop.Web` container image App Service-də; `Shop.Worker` Azure Functions-da.
> - Kanallar: Front Door → App Service (HTTPS), App Service → Azure SQL (TDS, Private Endpoint), Worker → Service Bus (AMQP).
> - Əlavə: Bicep/Terraform faylları və CI/CD pipeline-a istinad.


## 4.3.8 View-lar arasında asılılıqlar

Bir view-da dəyişiklik çox vaxt digər view-lara da təsir edir. Ona görə **iterativ** proses tövsiyə olunur: hər dəyişiklikdən sonra asılı view-lar yenilənir. Xüsusi asılılıqları sənədləşdirmək faydalıdır, çünki:

- Dizayn qərarları daha **başa düşülən** olur
- Dəyişikliklərin **təsiri** asan görünür
- Sistem hissələri arasındakı asılılıqlar daha aydın olur

View-lar arasında əlaqələr:

- **Context view** sistemi qonşuları ilə qarşılıqlı əlaqədə olan **qara qutu** kimi göstərir.
- **Building block view** və **runtime view** context view-dan **törəyir** və bir-biri ilə bağlıdır: building block-lar runtime-da qarşılıqlı əlaqəyə girir.
- **Deployment view** da (texniki) kontekstdə mövcuddur; building block view-un elementləri deployment view-un node-larına **yerləşdirilir**.

`Context  ->  Building block  <->  Runtime ;  Building block  ->  Deployment (node-lara yerləşir)`

## 4.3.9 View-ların iyerarxik dəqiqləşdirilməsi (hierarchical refinement)

Arxitektura səviyyəsi sistemin **yuxarı səviyyəli** təsviridir və iki məqsədə xidmət edir:

- Sonrakı, daha detallı dəqiqləşdirmələr üçün **ümumi təəssürat** vermək
- Yuxarı təşkilati və texniki səviyyələr üçün **abstrakt xülasə**, giriş istinadı olmaq

Burada "refinement" **dekompozisiya** (parçalama) mənasındadır.

**İyerarxiya belə qurulur:**

- **Səviyyə 0 — context view:** bütün sistem **black box** (qara qutu). Yalnız xarici interface-lər və funksionallıq görünür (**information hiding**). Bu səviyyə tam olaraq arxitekturaya aiddir.
- **Səviyyə 1:** sistem **white box** (ağ qutu) kimi açılır: daxili struktur, asılılıqlar, iş qaydası. İçindəki building block-lar isə yenə **black box**-dur.
- **Səviyyə 2, 3...:** həmin black box-lar növbə ilə white box kimi açılır.

`System (black box)  ->  System (white box: A, B)  ->  A (white box: C, D), B (white box: E, F)`

**Arxitektura ilə dizayn arasındakı keçid** axıcıdır. Arxitektura white box-ları daha da dəqiqləşdirə bilər, amma məcbur deyil; vacib hissələr kifayət qədər detallı yazılmalıdır. **Ən gec** modullar konkret obyekt yönümlü **class-lara** qədər dəqiqləşdiriləndə artıq **dizayn** başlayır. Bu nöqtədə arxitektura ilə dizayn və development komandası çox sıx işləməlidir. (Model-driven yanaşmada dəqiqləşdirmə hətta koda qədər gedə bilər.)

Dəqiqləşdirmə yalnız building block view-a aid deyil: **runtime view** da dəqiqləşdirilir. Məsələn, A blokunu C və D-yə böldünsə, C ilə D arasındakı ünsiyyəti göstərən yeni runtime diaqramı lazım ola bilər.

!img assets/images/cpsa_f/04-07-building-block-refinement.webp | Şəkil 4.9. Building block view-un səviyyə-səviyyə dəqiqləşdirilməsi

### Black box təsviri (şablon)

| Başlıq | Məzmun |
| Purpose / task | Bu hansı building block-dur, bir neçə sözlə vəzifəsi nədir |
| Input / output interface(s) | Başqalarına nə təqdim edir; hansı çağırış semantikası: call/return, sinxron/asinxron, push/pull, event |
| Fulfilled requirements | Hansı tələbləri ödəyir (istinadlar) |
| Variability | Hansı dəyişiklik və ya çevikliyə malik olmalıdır |
| Performance characteristics | Quality of Service (QoS) |
| Storage location / file | Mənbə kodu harada yerləşir |
| Other administrative info | Müəllif, versiya, tarix, dəyişiklik tarixçəsi |
| Open issues | Aydınlaşdırılmalı məsələlər |

Kitab nümunəsi: **EmailManagement** komponenti black box kimi: yalnız interface-ləri görünür (e-poçt göndər, qəbul et, götür, işləməni monitorinq et), içində necə qurulduğu göstərilmir.

### White box təsviri (şablon)

| Başlıq | Məzmun |
| Overview diagram | Daxili strukturu göstərən diaqram; xarici interface-lərin daxili bloklara necə ötürüldüyü (mapping / delegation) |
| Local building blocks | Daxili blokların cədvəli və ya siyahısı (hər biri növbəti səviyyədə yenə təsvir oluna bilər) |
| Local relationships | Daxili bloklar arasında asılılıqlar və əlaqələr |
| Design decisions | Bu strukturun niyə seçildiyi, hansı alternativlərin niyə rədd edildiyi və qərarların təsiri |

EmailManagement white box kimi açılanda, məsələn, **POP3**, **SMTP**, **SNMP** blokları və öz yazılmış digər bloklar görünə bilər.

**Black box vs white box:**

| | Black box | White box |
| Nə görünür | Yalnız xarici interface-lər və vəzifə | Daxili struktur, daxili bloklar, əlaqələr |
| Prinsip | Information hiding | Daxili quruluşun açılması |
| İyerarxiyada | Ən yuxarı səviyyə (context) və hər white box-un içindəki bloklar | Hər dəqiqləşdirmə addımının nəticəsi |
| Əsas şablon sahələri | Məqsəd, interface-lər, tələblər, QoS, kodun yeri, açıq məsələlər | Ümumi diaqram, lokal bloklar, lokal əlaqələr, dizayn qərarları |
| .NET analogiyası | `public interface IEmailService` və onun sənədi | Layihənin içi: `SmtpSender`, `ImapReader`, `HealthMonitor` class-ları və onların əlaqəsi |

!img assets/images/cpsa_f/04-10-blackbox-whitebox-template.webp | Şəkil 4.10. Black box və white box şablonları


## 4.4 Texniki / cross-cutting konseptlər

View-lar arxitektura təsvirinin əsas vasitəsidir. Bunlardan əlavə **texniki** və ya **cross-cutting (kəsişən) konseptlər** var. Kitab onları hazır həll kimi yox, **qısa konsept təsviri** kimi təqdim edir. Bu konseptlər hər arxitektura üçün vacib olmaya bilər, amma çox vaxt bir sistemdə yazılmış konsepti başqa sistemlərdə **təkrar istifadə** etmək olur.

Nümunələr: **flow control** (axının idarəsi), **error handling** (xəta idarəsi), **inteqrasiya**, **internationalization** (çoxdillilik), **persistence** (saxlama), **deployment**, logging, security və s.

### 4.4.1 Ölçülər (dimensions): niyə "kəsişən"?

Belə konseptlər arxitekturanın bir neçə (bəzən bütün) hissəsinə təsir edir və çox vaxt bir-birinə **ortoqonaldır** (bir-birindən asılı olmayan oxlar kimi):

- **Error handling** və **logging** demək olar ki, hər hissədə işlədilir, amma özləri müstəqildir (logging xətaları qeyd etmək üçün də istifadə oluna bilər).
- **Persistence** çoxqatlı arxitekturada adətən **bir qatda** inkapsulyasiya olunur, amma özü error handling və logging istifadə edir.
- Paylanmış, heterogen sistemlərdə (məs. federativ verilənlər bazaları) tipik kəsişən ölçülər: **autonomy** (muxtariyyət), **heterogeneity** (heterogenlik), **distribution** (paylanma).

>> .NET-də cross-cutting konsept nümunələri
> - Logging: Serilog + correlation ID hər sorğuda, bütün servislərdə eyni format.
> - Error handling: global exception middleware, `ProblemDetails` cavabları.
> - Security: ASP.NET Core authentication/authorization policy-ləri.
> - i18n: resource faylları, `IStringLocalizer`. Hamısı arxitektura sənədində bir dəfə konsept kimi yazılır, hər modulda təkrar yazılmır.

!img assets/images/cpsa_f/04-11-crosscutting-concepts.webp | Şəkil 4.11. Cross-cutting konseptlər bütün building block-ları kəsir

### 4.4.2 Error handling (xəta idarəsi)

İstismar xətaları və qismən sıradan çıxmalar normal gündəlik haldır. Arxitekturanın əsas sualı: **əvvəlcədən görünən xətalar** sistem işləyərkən necə idarə olunacaq? Məsələn, formal olaraq yanlış istifadəçi daxiletməsini tutmaq və ya qoşulu verilənlər bazası düşəndə "məntiqli" reaksiya vermək.

Arxitektura və development komandasının həll etməli olduğu tipik məsələlər:

- **Xəta hallarını müəyyən etmək**
- Görünən xətalara **uyğun reaksiyaları** müəyyən etmək:
-- kateqoriyalara və **ciddilik səviyyələrinə** bölmək
-- **funksional** (biznes) və **texniki** xətaları ayırmaq
- Xətaların **təsirini minimuma endirmək**
- Səbəbin **diaqnozunu** asanlaşdırmaq: nə səhv oldu, harada oldu, niyə oldu
- **Xətanın qarşısını almaq:** müəyyən olunan risklər üçün erkən xəbərdarlıq, emalda müəyyən tolerantlığa icazə vermək
- Xəta idarəsinin **texnologiyasını** seçmək: məs. C-də status kodu qaytarmaq, Java və ya C#-da exception (stack trace ilə)

Arxitektin vəzifəsi **başdan-başa (end-to-end)** xəta idarəsini təmin etməkdir: yalnız "yaxşı ssenaridə" işləyən proqram praktikada yararsızdır.

Funksional vs texniki xəta nümunəsi: "balans kifayət deyil" funksional xətadır (istifadəçiyə aydın mesaj, HTTP 422); "SQL timeout" texniki xətadır (retry, log, istifadəçiyə ümumi mesaj, HTTP 503).

### 4.4.3 Security (təhlükəsizlik)

Security də tipik cross-cutting mövzudur və real layihələrdə çox vaxt **çox gec** düşünülür. Demək olar ki, bütün tətbiqə təsir edir: UI-dan (login, script hücumlarından qorunma), bütün kod boyunca (məs. buffer overflow), verilənlər bazasına və onun istifadəçilərinin hüquqlarına qədər.

Proqramdan əlavə **təşkilati tədbirlər** də lazımdır: istifadəçi qrupları və rolları administrasiya ilə razılaşdırmaq, müntəzəm security audit-lər planlaşdırmaq, həssas şəxsi data olanda işçi nümayəndələrini cəlb etmək.

**Minimum həll edilməli security məsələləri:**

| Məqsəd | Mənası | .NET / Azure nümunəsi |
| **Authentication** (autentifikasiya) | Göndərənin kim olduğunu müəyyən etmək | Entra ID, OpenID Connect, JWT |
| **Authorization** (avtorizasiya) | Kimliyə görə hüquqlar vermək | Role və policy əsaslı `[Authorize]` |
| **Integrity** (bütövlük) | Qorunan datanın dəyişdirildiyini aşkar etmək | Hash, rəqəmsal imza, HMAC |
| **Confidentiality** (məxfilik) | Data ötürülərkən və saxlanarkən icazəsiz şəxslər oxuya bilməsin | TLS, şifrələmə (TDE), Key Vault |
| **Non-repudiation** (inkar edilməzlik) | Mesajın göndərilməsi və ya alınması sonradan inkar edilə bilməsin | İmzalanmış mesajlar, audit log |
| **Availability** (əlçatanlıq) | Gözlənilməz və ya qəsdən törədilən nasazlıqlara qarşı durmaq | Rate limiting, DDoS qorunması, redundancy |


## 4.5 Arxitektura və implementasiya

Nə vaxtsa arxitektura təsviri və onun dəqiqləşdirmələri **icra olunan koda** çevrilməlidir. Bu çevrilmənin **sənədləşdirilmiş qayda və spesifikasiyaları** çox faydalıdır. Məsələn: "UML komponent X müvafiq interface-li bir class kimi implementasiya olunur", "build bu skriptlərlə edilir", "kod strukturu filan standarta uyğundur".

Bu qaydaları kim yazır, layihənin təşkilindən asılıdır: böyük layihə və təşkilatlarda çox vaxt dizayn və implementasiya komandası, kiçik komandalarda isə arxitekt özü. Qaydalar həm development, həm də sonrakı **maintenance** zamanı kömək edir. (Bütün kod model-driven generasiya olunursa, qaydalar model və generatorun içindədir.)

**CoCoME-nin implementasiya qaydaları (qısa):**

- **Dizayn / kod strukturu:** hər UML komponent bir Java paketinə uyğundur; komponentin təqdim etdiyi interface-lər həmin paketdədir; implementasiya class-ları həmişə **"impl"** adlı alt paketdədir. Beləliklə diaqramdan koda keçmək asandır.
- **Build:** Ant və build.xml ilə tərcümə və paketləmə; nəticə bir .jar faylı.
- **Run:** konsoldan işə salınır; əsas parametrlər (kassa və mağaza sayı) properties faylındadır; detallar readme, kod şərhləri və Javadoc-dadır.

>> .NET analoqu
> - Hər building block = ayrıca .NET layihəsi (və ya namespace); interface-lər `Contracts` qovluğunda `public`, implementasiya `internal`.
> - Build: `dotnet build` / `dotnet publish`, CI pipeline (GitHub Actions və ya Azure DevOps).
> - Run və konfiqurasiya: `appsettings.json`, environment variable-lar, README.
> - Qaydaları avtomatik yoxlamaq üçün architecture test-lər (məs. NetArchTest: "Domain heç vaxt Infrastructure-dan asılı olmamalıdır").

## 4.6 Arxitektura üçün sənəd növləri

Arxitektura məlumatı adətən bir neçə fərqli sənədə paylanır:

| Sənəd | Məqsəd | Ölçü / auditoriya |
| **Central architecture description** (mərkəzi arxitektura təsviri) | Arxitekturaya aid bütün məlumatın əsas sənədi | Böyük ola bilər; bütün texniki stakeholder-lər |
| **Architecture overview** (arxitektura icmalı) | Mərkəzi təsvirin qısa, asan oxunan xülasəsi | Mümkünsə **30 səhifədən çox olmasın** |
| **Document overview** (sənəd icmalı) | Bütün arxitektura sənədlərinin indeksi və asılılıqları; **kim nəyi hansı ardıcıllıqla** oxumalıdır | Layihə və ya tətbiq üzrə bir kataloq |
| **Overview presentation** (icmal təqdimatı) | Arxitekturanı slaydlarla təqdim etmək | Texniki: **maksimum 1 saat**; menecment variantı: **10 dəqiqə** (əsas fikirlər və biznes faydası) |
| **Architecture wallpaper** (arxitektura "divar kağızı") | Poster ölçüsündə çaplar: view-lar, dəqiqləşdirmələr, keyfiyyət aspektləri; divarda interaktiv müzakirə üçün | Müzakirə üçün əla, amma çox böyük həcm implementasiya, test və əməliyyat edənləri **qorxuda** bilər |
| **Documentation handbook** (sənədləşmə bələdçisi) | Bütün layihə sənədlərinin quruluşu və funksiyası; istifadə olunan **notasiyaların izahı** | Bütün oxucular |
| **ADR** (Architecture Decision Record) | Bir arxitektura qərarını sabit formatda sənədləşdirmək | Hər qərar üçün ayrıca qısa sənəd |
| **Technical information** (texniki məlumat) | Development metodları, proqramlaşdırma qaydaları, build, işə salma, test | Developer və testerlər |
| **External interface documentation** | Xaricə görünən interface-lərin sənədi | Qonşu sistemlərin komandaları, inteqrasiya edənlər |

### 4.6.1 Mərkəzi arxitektura təsviri

Mümkün qədər arxitekturaya aid bütün məlumatı saxlayır:

- Arxitekturanın vəzifəsi, məqsədləri (vision), **keyfiyyət tələbləri** və stakeholder-lər
- Texniki və təşkilati **şərtlər və məhdudiyyətlər** (constraints)
- **View-lar**, qərarlar və istifadə olunan pattern-lər
- **Texniki konseptlər** (cross-cutting)
- Keyfiyyət qiymətləndirmələri
- Müəyyən edilmiş **risklər**

Şablon çox faydalıdır: məsələn, **arc42** şablonu bu fəsildə deyilənlərə çox yaxındır.

Sənəd böyüyə bilər, ona görə saxlamaq üçün müxtəlif alətlər var:

- **Adi sənədlər** (Word və s.): istifadəsi asandır, çox böyüməyənə qədər
- **CASE / MDA / UML alətləri:** güclü hesabat generasiyası; ilkin konfiqurasiya xərci böyükdür (xüsusən kiçik layihədə), amma maintenance-da **avtomatlaşdırma** üstünlüyü verir: diaqram və kod hissələri copy-paste olmadan yeni versiyaya düşür
- **HTML səhifələr və wiki-lər** (məs. Confluence): sənəd və modeling alətləri arasında praqmatik kompromis
- **Hibrid** formalar (məs. docs-as-code: Markdown + diaqramlar git-də)

!img assets/images/cpsa_f/04-12-arc42.webp | Şəkil 4.12. arc42 şablonunun 12 bölməsi

### 4.6.7 Architecture Decision Record (ADR)

**ADR** arxitektura qərarını **sabit formatda**, hər qərarı **ayrıca** sənəd və ya bölmədə sənədləşdirmək üsuludur. Əsas diqqət təkcə nəticəyə yox, qərar anındakı **fərziyyələrə, motivlərə və təsir edən amillərə** yönəlir. Formatı **Michael Nygard** 2011-də təklif edib.

| Bölmə | Nə yazılır |
| **Title** | Qərarın mövzusunu aydın deyən başlıq |
| **Context** | Qərara təsir edən amillər, sərhəd şərtləri, əvvəlki qərarlar; niyə indi qərar lazımdır |
| **Decision** | Kontekstə "cavab": nə qərara alındı; çox vaxt müzakirə olunan variantlar da burada |
| **Status** | Qüvvədədir, sadəcə təklifdir, yoxsa artıq köhnəlib (superseded) |
| **Consequences** | Qərardan sonra kontekst necə dəyişir; **həm müsbət, həm mənfi** təsirlər səmimi yazılır |

>> ADR nümunəsi (qısa)
> **Title:** ADR-007: Sifariş hadisələri üçün Azure Service Bus istifadəsi
> **Context:** Sifariş, ödəniş və anbar servisləri ayrı deploy olunur; sinxron REST zəncirində bir servis düşəndə sifariş itir. Komanda Azure-u bilir, RabbitMQ-nu idarə edəcək DevOps resursu yoxdur.
> **Decision:** Servislər arası hadisələr Service Bus topic-ləri ilə asinxron ötürülür; outbox pattern ilə.
> **Status:** Accepted (2026-12).
> **Consequences:** (+) dayanıqlılıq artır, servislər müstəqil olur; (−) eventual consistency, mesaj sırası və təkrarı (idempotency) üçün əlavə iş, Azure-a bağlılıq.

!img assets/images/cpsa_f/04-13-adr.webp | Şəkil 4.13. ADR quruluşu: hər qərar üçün ayrıca qeyd

### 4.6.9–4.6.10 Xarici interface-lərin sənədləşdirilməsi və şablonu

Xaricə görünən interface-lər sistemin kontekstlə qarşılıqlı əlaqəsi üçün **mərkəzi əhəmiyyət** daşıyır və real layihələrdə tez-tez **vaxt aparan problem** sahəsinə çevrilir. Tövsiyə: onlara **layihənin əvvəlində** çox diqqət ver, hələ detalları asan dəyişmək mümkün olanda. Gözəl diaqramlara və ya UML-in son sintaktik incəliklərinə enerji sərf etməkdənsə, interface sənədinə vaxt ayırmaq daha sərfəlidir.

**Interface təsviri şablonu:**

| Başlıq | Məzmun |
| Identification | Interface-in dəqiq adı və **versiyası** |
| Resources provided | **Sintaksis:** API, metod imzaları (IDL, WSDL, **OpenAPI/Swagger**). **Semantika:** çağırışın təsiri: yaranan hadisələr, dəyişən data, vəziyyət dəyişikliyi, digər yan təsirlər, istifadə məhdudiyyətləri |
| Error scenarios | Xəta halları və onların necə idarə olunduğu |
| Variability and configurability | Davranış konfiqurasiya ilə dəyişə bilərmi |
| Quality characteristics | Bu interface üçün keyfiyyət tələbləri: əlçatanlıq, performans, təhlükəsizlik, paralel işləmə qabiliyyəti |
| Design decisions | Dizaynın səbəbləri, hansı alternativlər niyə rədd edildi |
| Notes | Qeydlər, istifadə nümunələri |

LG 3-7 həmçinin **daxili (internal)** və **xarici (external)** interface-ləri ayırmağı tələb edir: xarici interface sistemin sərhədindən keçir (context view-da görünür, başqa komandalar ondan asılıdır, dəyişmək çətindir, versiyalama vacibdir); daxili interface building block-lar arasındadır (building block view-da görünür, komanda daxilində daha asan dəyişir).


## 4.7 Sənədləşmə üçün best-practice qaydaları

Bu qaydalar bütün arxitektura sənədlərinə aiddir və əsasən **oxunaqlılıq** və **uyğunluq** üçündür.

| # | Qayda | Mahiyyəti |
| 1 | **Oxucunun baxışından yaz** | Sənəd yazıldığından daha çox oxunur. Həddən artıq jarqondan qaç; vacib terminləri **glossary**-də izah et; fikirləri məntiqi ardıcıllıqla düz, şablon istifadə et |
| 2 | **Lazımsız təkrardan qaç** | Təkrar yalnız istifadəni və ya saxlamanı ciddi asanlaşdırırsa. Kiçik fərqli təkrarlarda soruş: fərq qəsdəndir? Vacibdir? **Müxtəlif baxışlardan sənədləşmə təkrar sayılmır** |
| 3 | **Qeyri-müəyyənlikdən qaç** | Həddən artıq şərh azadlığı ikimənalılıq yaradır. Formal dillər kömək edir (praktikada az istifadə olunur). UML kimi notasiyada simvolların mənasını izah et. **Şifahi və yazılı** sənəd üst-üstə düşməlidir: eyni terminlər və arqumentlər |
| 4 | **Standart struktur və ya şablon** | Tanınma dəyəri verir, istinadı asanlaşdırır ("müştəri sisteminin building block view-una bax"); nəyin tam, nəyin natamam olduğunu görməyə kömək edir. Strukturu oxucuya izah et |
| 5 | **Vacib qərarları yazılı əsaslandır** | Şirkət siyasətinə istinad, **rədd edilmiş alternativlər**, üstünlük və çatışmazlıqlar. Yeni şərtlərdə qərara qayıdanda müzakirəyə vaxt qənaət edir |
| 6 | **Sənədin istifadəyə yararlılığını yoxla** | Buraxmadan əvvəl hədəf qrupun nümayəndələri ilə **review**; yalnız onlar düzgün məlumatın düzgün formada olduğunu deyə bilər. Review prosesinin özünü də müntəzəm yaxşılaşdır |
| 7 | **Səliqəli (yüklənməmiş) diaqramlar** | İnsan diaqramda təxminən **7±2** (5–9) elementlə rahat işləyir. İstisna: architecture wallpaper |
| 8 | **Müntəzəm yeniləmə** | Yenilənməyən sənəd natamam olur, istifadəsi azalır, etibar itirir və lazımsız suallara səbəb olur. Amma qərarlar çox tez dəyişirsə, hər dəfə yeniləmə: "toz yatana qədər" gözlə, **sabit sinxronizasiya tarixləri** təyin et |

>> Side Note: Qayda 9 (indiki Foundation kurrikulumundan kənardır)
> Sənədin **dəyişdirilmə asanlığını** arxitekturanın həyat dövrünə uyğunlaşdır. Erkən mərhələdə arxitektura tez-tez dəyişir: sənəd yüngül və sürətli olsun. İllərdir mövcud olan arxitekturada dəyişikliklər yavaş və ehtiyatlıdır: sənəd daha formal, review və təsdiq prosesi ilə. Tənzimləmə vasitələri: detal səviyyəsi, format, əlçatanlıq, diaqramların formallığı, review/dəyişiklik/release prosesinin olub-olmaması.

## 4.8 Alternativ arxitektura framework-ları

Fəsil 2-dəki **ISO/IEC/IEEE 42010:2011** standartından və iSAQB yanaşmasından başqa da çoxlu framework var. Bəziləri software arxitekturası, bəziləri daha geniş **enterprise architecture** üçündür:

- **4+1** (Kruchten)
- **DoDAF** (ABŞ Müdafiə Nazirliyinin framework-u)
- **OMG-MDA** (Model-Driven Architecture)
- **SAGA** (Almaniya hökumətinin e-government standartı)
- **SAP Enterprise Architecture Framework**
- **TOGAF** (The Open Group Architecture Framework)
- **Zachman Framework**

Kurrikulum (LG 3-9) həmçinin **arc42**-ni və 42010-u (əvvəlki adı IEEE 1471) xatırladır. Bunların **əsas xüsusiyyətlərini tanımaq** kifayətdir, detallı bilik tələb olunmur.

### 4.8.1 4+1 framework (Kruchten, 1995)

View-larla arxitektura təsvirinin ən çox istinad olunan modelidir; iSAQB və arc42 oxşar ideyalara əsaslanır. Dörd view **ssenarilərin** (scenarios, "+1") ətrafında yerləşir: ssenarilər (use case-lər) digər view-ları birləşdirir və yoxlayır.

| 4+1 view | Nəyə baxır | Əsas auditoriya | iSAQB qarşılığı |
| **Logical view** | Funksional baxış, məs. yuxarı səviyyəli class diaqramları | Son istifadəçi (funksionallıq) | Building block view (funksional hissə) |
| **Development view** | Development baxışı, məs. UML component diaqramları | Developer (software management) | Building block view (kod strukturu) |
| **Process view** | Proseslər, paralellik, performans, miqyaslanma | Sistem inteqratoru | **Runtime view** |
| **Physical view** | Proqramın texniki sistemlərə yerləşdirilməsi | Sistem mühəndisi (topologiya, kommunikasiya) | **Deployment view** |
| **Scenarios (+1)** | View-ları birləşdirən use case-lər | Hamı | Runtime ssenariləri, context view ilə əlaqəli |

!img assets/images/cpsa_f/04-14-4plus1.webp | Şəkil 4.14. Kruchten-in 4+1 modeli

### 4.8.2 SAGA

**SAGA** (Standards and Architectures for e-Government Applications) Almaniya Federal Daxili İşlər Nazirliyinin rəhbərliyi ilə hazırlanıb. Məqsədləri: **interoperability**, risk xərclərinin azaldılması, açıqlıq, miqyaslanma və tətbiqlərin təkrar istifadəsi. Almaniyada dövlət tenderlərində tez-tez tələb olunur. İçində arxitektura tövsiyələri, data və proses modelləşdirmə metodları, texniki tələblər (təhlükəsiz infrastruktur), standartlar (XML, XSD) və middleware texnologiyaları (Java EE, .NET) var.

## 4.9 Bilik yoxlaması: LG-lər nə gözləyir

Kitab bu bölmədə kurrikulumdan daha detallı çıxarış verir. Qısa xülasəsi (imtahanda nəyi bacarmalısan):

| LG | Bacarmalı olduğun |
| 3-1 | Texniki sənədləşmənin əsaslarını və **keyfiyyət xüsusiyyətlərini** izah etmək (bax: 4.7 qaydaları) |
| 3-2 | Sənədlə dizayn, implementasiya və inkişafı dəstəkləmək; müxtəlif hədəf qrupların fərqli tələblərini anlamaq; müxtəlif müəlliflərin töhfələrini üslub və məzmunca uyğunlaşdırmaq; **şifahi və yazılı** ünsiyyəti uzlaşdırmaq; şablon və model əsaslı sənədləşmənin faydası; sənədin tələblərdən, risklərdən, prosesdən asılılığı; sənədi vəziyyətə uyğunlaşdırmaq |
| 3-3 | View-lar üçün uyğun UML diaqramlarını bilmək; UML-in **alternativlərini** bilmək (flow diagram, nömrələnmiş siyahı, BPMN) |
| 3-4 | Əsas view-ların tərifini və əhəmiyyətini izah etmək, onları tətbiq etmək |
| 3-5 | Sistemin kontekstini və xarici interface-lərini göstərmək; **funksional və texniki konteksti** ayırmaq |
| 3-6 | Tipik cross-cutting konseptləri sənədləşdirmək və çatdırmaq |
| 3-7 | Interface təsviri və spesifikasiyası yazmaq; **daxili və xarici** interface-ləri ayırmaq |
| 3-8 | Qərarların sistemli çıxarılmasını sənədləşdirmək və əsaslandırmaq; qərarlar arasındakı **qarşılıqlı asılılıqları** görmək; **ADR** istifadə etmək |
| 3-9 | 4+1, TOGAF, ISO 42010, arc42 kimi framework-ların əsas xüsusiyyətlərini; yoxlama siyahısı (checklist) ideyalarını; sənədləşmə alətlərini tanımaq |


## Fəsil 4 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| architecture view | arxitektura görünüşü | Sistemin müəyyən baxış bucağından təsviri, vacib olmayanı gizlədir |
| viewpoint | baxış bucağı | View-un hansı stakeholder və maraq üçün qurulduğu |
| context view | kontekst görünüşü | Sistem qara qutu kimi, xarici sistemlər, istifadəçilər, interface-lər |
| functional / technical context | funksional / texniki kontekst | Kim nə datanı mübadilə edir / hansı kanal, protokol, node ilə |
| building block view | komponentlər görünüşü | Statik struktur: bloklar və əlaqələri |
| runtime view | icra zamanı görünüşü | Blok instance-larının işləyərkən qarşılıqlı əlaqəsi |
| deployment (infrastructure) view | yerləşdirmə (infrastruktur) görünüşü | Artefaktların node-lara, serverlərə, şəbəkəyə bağlanması |
| node | qovşaq | Artefaktların işlədiyi texniki element (server, konteyner, cihaz) |
| artifact | artefakt | Fiziki iş nəticəsi: .dll, .jar, skript, image |
| element catalog | element kataloqu | Diaqramdakı elementlərin, əlaqələrin, interface-lərin siyahısı |
| variability | dəyişkənlik | Changeability (dəyişdirmə) və flexibility (genişləndirmə) |
| black box | qara qutu | Yalnız interface və vəzifə görünür (information hiding) |
| white box | ağ qutu | Daxili struktur, lokal bloklar və əlaqələr açıqdır |
| hierarchical refinement | iyerarxik dəqiqləşdirmə | Black box-ları səviyyə-səviyyə white box kimi açmaq (dekompozisiya) |
| cross-cutting concept | kəsişən konsept | Bir çox hissəyə təsir edən texniki mövzu: logging, security, error handling |
| error handling | xəta idarəsi | Xətaları tanımaq, təsnif etmək, reaksiya, diaqnoz, qarşısını almaq |
| authentication / authorization | autentifikasiya / avtorizasiya | Kimsən / nəyə icazən var |
| integrity / confidentiality | bütövlük / məxfilik | Dəyişiklik aşkarlanır / icazəsiz oxuna bilmir |
| non-repudiation | inkar edilməzlik | Mesajın göndərilməsi və ya alınması inkar edilə bilməz |
| central architecture description | mərkəzi arxitektura təsviri | Arxitekturanın əsas, tam sənədi (məs. arc42 şablonu ilə) |
| architecture overview | arxitektura icmalı | Qısa xülasə, ideal halda 30 səhifəyə qədər |
| architecture wallpaper | arxitektura "divar kağızı" | Divardakı poster ölçülü view-lar, müzakirə üçün |
| documentation handbook | sənədləşmə bələdçisi | Sənədlərin quruluşu və notasiyaların izahı |
| ADR (Architecture Decision Record) | arxitektura qərarı qeydi | Title, Context, Decision, Status, Consequences (Nygard, 2011) |
| interface description | interface təsviri | Ad/versiya, sintaksis + semantika, xətalar, keyfiyyət, qərarlar |
| internal / external interface | daxili / xarici interface | Bloklar arası / sistem sərhədindən keçən |
| arc42 | arc42 | Praqmatik arxitektura sənədi şablonu; iSAQB view-ları buna əsaslanır |
| 4+1 view model | 4+1 modeli | Logical, development, process, physical + scenarios (Kruchten) |
| BPMN | biznes proses notasiyası | Runtime view-da biznes prosesləri üçün UML alternativi |
| EPC | hadisə əsaslı proses zənciri | Menecment səviyyəsində proses axını diaqramı |
| 7±2 rule | 7±2 qaydası | Bir diaqramda təxminən 5–9 element |

## İmtahan üçün vacib

>> Fəsil 4: təkrar üçün qısa siyahı
> - iSAQB-nin 4 əsas view-u: **context, building block, runtime, deployment**. Onlar **arc42**-yə, arc42 isə **4+1**-ə əsaslanır. Əlavə view-lar (data/ER, big picture, ekran) mümkündür, amma hər biri xərcdir.
> - **Context view:** sistem ortada **black box**; xarici aktorlar, bütün xarici interface-lər (növ, data, protokol, sinxron/asinxron). Sistemin **sərhədini** müəyyən edir. **Funksional və texniki** kontekst fərqlənir.
> - **Building block view:** **statik** struktur; hər blokun adı, məsuliyyəti, interface-i, koda istinadı. Əsas UML: component, package, (dəqiqləşdirmədə) class.
> - **Runtime view:** **dinamika**, bütün sistemi yox, **vacib ssenariləri** göstərir. Notasiya: sequence, activity, communication, flow diagram, **nömrələnmiş siyahı**, pseudocode, BPMN.
> - **Deployment view:** komponent və artefaktlar **node-lara** yerləşir (1:1 və ya m:n); ən vacib auditoriya **operatorlardır**.
> - View-lar asılıdır: building block və runtime context-dən törəyir; building block-lar deployment node-larına yerləşir. Dəyişiklikdən sonra asılı view-ları yenilə (iterativ).
> - **Hierarchical refinement:** context = səviyyə 0 black box → səviyyə 1 white box → içindəki black box-lar yenə açılır. Class səviyyəsinə çatanda ən gec **dizayn** başlayır. Runtime view da dəqiqləşdirilə bilər.
> - Black box şablonu: məqsəd, interface-lər, tələblər, variability, **QoS**, kodun yeri, açıq məsələlər. White box şablonu: ümumi diaqram, **lokal bloklar, lokal əlaqələr, dizayn qərarları**.
> - View təsviri şablonu: qısa təsvir, diaqramlar, **element kataloqu**, variability (changeability vs flexibility), arxa plan məlumatı.
> - Prinsip: **"mümkün qədər az formalizm, lazım olduğu qədər çox"**; həcmi risk və mürəkkəblik müəyyən edir.
> - UML 2.3: **14 diaqram** (7 struktur + 7 davranış). UML universal deyil; qeyri-standart diaqramda **legend** mütləqdir.

>> Fəsil 4: təkrar (davamı)
> - **Cross-cutting konseptlər** (error handling, logging, persistence, security, i18n...) bir çox hissəyə təsir edir, bir-birinə ortoqonaldır, bir dəfə konsept kimi yazılır və təkrar istifadə olunur.
> - Error handling: xəta hallarını tap, kateqoriya və ciddilik, **funksional vs texniki**, diaqnoz (nə, harada, niyə), qarşısını almaq; **end-to-end** olmalıdır.
> - Security minimumu: **authentication, authorization, integrity, confidentiality, non-repudiation, availability**; həm də təşkilati tədbirlər.
> - Sənəd növləri: mərkəzi təsvir, icmal (≤30 səh.), sənəd icmalı (kim nəyi oxusun), təqdimat (1 saat / menecment 10 dəq.), wallpaper, handbook, **ADR**, texniki məlumat, xarici interface sənədi.
> - **ADR** (Nygard, 2011): **Title, Context, Decision, Status, Consequences**; həm müsbət, həm mənfi nəticələr yazılır.
> - Xarici interface-lərə **erkən** diqqət ver; şablon: identifikasiya + versiya, sintaksis və **semantika**, xəta ssenariləri, keyfiyyət, qərarlar.
> - Best practice qaydaları: oxucu baxışı, lazımsız təkrar yox, ikimənalılıq yox (şifahi = yazılı), standart struktur, qərarları əsaslandır, **review** ilə yararlılığı yoxla, diaqramda **7±2** element, **müntəzəm yeniləmə** (amma "toz yatanda").
> - Framework-lar: 4+1 (logical, development, process, physical + scenarios), TOGAF, Zachman, DoDAF, MDA, SAGA, ISO/IEC/IEEE 42010, arc42. Process view ≈ runtime, physical view ≈ deployment.
