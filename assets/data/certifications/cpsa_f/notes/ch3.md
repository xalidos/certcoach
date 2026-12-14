# Fəsil 3: Arxitekturanın dizaynı (Designing Software Architectures)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> Bu fəsil haqqında
> Fəsil 3 kitabın ən böyük və imtahan üçün ən "dolu" fəslidir. Burada dizayn prosesi, təsir amilləri, dizayn prinsipləri (coupling, cohesion, SOLID), arxitektura nümunələri (layers, pipes and filters, MVC, microservices və s.) və deployment mövzuları var.
> Kitabda **"Side Note"** yazılan bölmələr (DDD, global analysis, evolutionary architecture, MDA, SOA, design patterns, DevOps) hazırkı Foundation kurrikulumunda əsas mövzu deyil, imtahan üçün prioriteti aşağıdır. Onları qısa xülasə kimi verirəm, işarələnib.
> Hər bölmədə .NET/C# dünyasından kiçik nümunələr var ki, ideyanı öz işinlə əlaqələndirə biləsən.

## Fəslin əsas ideyası

Arxitektura dizaynı **yaradıcı prosesdir**, amma bu o demək deyil ki, bir arxitekt otaqda tək oturub "ilham" gözləyir. Mürəkkəb sistemlərdə bu yanaşma uğursuz olur:

- Heç kim bütün tələbləri və öz qərarlarının bütün nəticələrini təkbaşına yadda saxlaya bilməz.
- Razılaşdırılmamış dizaynı komanda və digər tərəflər ziddiyyətsiz qəbul etməyəcək.
- Ona görə **bütün tərəflərlə ünsiyyət** dizaynın uğur amilidir.

Fəslin ardıcıllığı: əvvəl dizayn prosesinin ümumi mənzərəsi, sonra təsir amilləri, sonra sınanmış prinsiplər və heuristikalar, arxitektura yönümlü yanaşmalar, yaxşı dizayn texnikaları və nəhayət architectural və design patterns.

## 3.1 Kurrikulumla əlaqə

Bu fəsil iSAQB kurrikulumunun **"Design and development of software architectures"** hissəsinə uyğundur. Əhatə olunan öyrənmə məqsədləri (learning goals):

| LG | Mövzu (öz sözlərimlə) |
| LG 1-11 | Paylanmış sistemlərin çətinlikləri (şəbəkə kəsilməsi, ardıcıllıq, split-brain) |
| LG 2-1 | Arxitektura işləmək üçün yanaşma və heuristikaları seçmək və tətbiq etmək |
| LG 2-2 | Arxitekturanı dizayn etmək (decomposition, building block-lar, interfeyslər, view-lar) |
| LG 2-3 | Arxitekturaya təsir edən amilləri tapmaq və nəzərə almaq |
| LG 2-4 | Cross-cutting konseptləri dizayn və implementasiya etmək |
| LG 2-5 | Vacib həll nümunələrini (patterns) bilmək və yerində tətbiq etmək |
| LG 2-6 | Dizayn prinsiplərini izah etmək və istifadə etmək |
| LG 2-7 | Building block-lar arasında asılılıqları idarə etmək |
| LG 2-8 | Keyfiyyət tələblərini uyğun yanaşma və texnikalarla təmin etmək |
| LG 2-9 | Interfeysləri dizayn etmək və müəyyən etmək |
| LG 2-10 | Software deployment-in əsas prinsiplərini bilmək |


## 3.2 Dizayn prosesinin ümumi mənzərəsi

### İki ölçü

Dizayn zamanı arxitekt ən azı **iki ölçüdə** hərəkət edir:

- **Abstraksiya səviyyələri arasında** yuxarıdan aşağı (top-down) və aşağıdan yuxarı (bottom-up).
- **Dizayn fəaliyyətləri arasında** davamlı, iterativ və inkremental keçidlər.

### Dörd abstraksiya səviyyəsi

| Səviyyə | Nə var orada | Kimlə danışırsan |
| **Requirements and constraints** (tələblər və məhdudiyyətlər) | Funksional və qeyri-funksional tələblər, standartlar, şərtlər. Dizaynın **girişi** budur | Müştəri, istifadəçi, requirements engineer, product/project manager |
| **Architectural style and technical infrastructure** (arxitektura üslubu və texniki infrastruktur) | Məs. "3 qatlı arxitektura, web üzərindən zəngin klient" kimi böyük qərarlar | Arxitektlər, əməliyyat (operations) |
| **Functional and technical architecture level** (funksional və texniki arxitektura) | Konkret funksional və texniki komponentlər və onların qarşılıqlı əlaqəsi | Arxitektlər, dizaynerlər |
| **Program design and implementation** (proqram dizaynı və implementasiya) | Kod, konfiqurasiya, data faylları. Arxitekturanın son məqsədi | Proqramçılar, testerlər |

Ortadakı iki səviyyə arxitekturanın özüdür. Kitab qeyd edir ki, səviyyələrin sayı fərqli ola bilər (məs. MDA daha çox səviyyə istifadə edir), amma bu 4 səviyyə ümumi çərçivədir.

### Dörd əsas fəaliyyət

- **Tələb və məhdudiyyətlərin təhlili**: yuxarı səviyyədən gələn girişdən **qərar meyarları** çıxarmaq (məs. sistemi hansı meyara görə hissələrə bölək?).
- **Arxitektura view-larının və texniki konseptlərin hazırlanması**: əsl dizayn işi. Building block-ları tapmaq, variantlar hazırlamaq, meyarlara görə ən yaxşısını seçmək. Dizayn mahiyyətcə **qərar verməkdir**.
- **Arxitektura və dizayn qərarlarının qiymətləndirilməsi**: məs. əvvəlcədən yazılmış ssenariləri "oynadıb" arxitekturanı yoxlamaq.
- **İmplementasiyanın dəstəklənməsi və yoxlanması**: aşağı səviyyədə komandaya kömək. Lazım olsa, arxitekt kod da yaza bilər.

Bu fəaliyyətlərin **sabit ardıcıllığı yoxdur**. Arxitekt onları demək olar ki, paralel aparır, layihənin vəziyyətinə görə hansına daha çox vaxt ayıracağını seçir. Amma məntiqi ardıcıllıq təxminən yuxarıdakı kimidir.

>> Niyə iterativ və inkremental?
> **Iterativ**: yeni məlumat və feedback gəldikcə qərarları təkrar nəzərdən keçirmək. **İnkremental**: işi kiçik addımlarla irəli aparmaq.
> Dizayn yaradıcı iş olduğu üçün xətti (waterfall kimi) ardıcıllıqla getmir. Bu yanaşma qeyri-müəyyənliklə mübarizəyə kömək edir və dizayn problemlərini **erkən** görməyə imkan verir.

!img assets/images/cpsa_f/03-01-design-process.webp | Şəkil 3.1. Dizayn prosesi: 4 abstraksiya səviyyəsi və 4 iterativ fəaliyyət

### Səviyyələr arasında keçid: praktiki nümunə

Fərz et ki, arxitekt "üslub və infrastruktur" səviyyəsində iki deployment variantını müqayisə edir: **brauzerdə işləyən zəngin web tətbiq** (məs. Blazor WebAssembly və ya React SPA) və **masaüstü fat client** (məs. WPF). Mövcud meyarlara görə ikisi də eyni dərəcədə uyğundur.

Bu zaman arxitekt **səviyyəni dəyişir**: tələblər səviyyəsinə qalxır, requirements analyst ilə danışır, "qərar verə bilmirəm, deməli hansısa tələb çatışmır" deyir. Stakeholder-lərlə müzakirədən sonra yeni tələb çıxır (məs. "sistem quraşdırma olmadan istənilən kompüterdən açılmalıdır"). Arxitekt geri qayıdır, meyar kataloquna bunu əlavə edir və artıq web variantını əsaslandırılmış şəkildə seçir.

Real həyatda bu, zənglər, görüşlər və workshop-larla olur. Vacib olan budur: arxitekt hər an **hansı səviyyədə və hansı fəaliyyətdə** olduğunu bilməlidir, çünki ünsiyyət tərəfdaşları və məqsədlər buna görə dəyişir.

### Başlanğıcda nə etməli?

İlk prioritet mümkün qədər çox məlumat toplamaqdır:

- Layihə üçün lazım olan **domen biliyi** və texniki biliyi əldə etmək.
- Təşkilatda mövcud sistemləri tapmaq və nə qədərinin **yenidən istifadə** oluna biləcəyini yoxlamaq.
- Oxşar işi görən **hazır məhsullar** (third-party) varmı, baxmaq.
- Uyğun həll yanaşmaları üçün ədəbiyyat oxumaq.

Sonra **sistemin mərkəzi ideyası** bir neçə cümlə ilə yazılır: əsas vəzifəsi nədir, domenin ən vacib terminləri hansılardır. Bu çox vaxt sistemi üç kateqoriyadan birinə aid etməyə imkan verir və növbəti sualları müəyyən edir:

| Kateqoriya | Tipik suallar |
| **Information system** (informasiya sistemi) | Layered arxitektura uyğundurmu? İnteraktiv, yoxsa batch? Hansı biznes prosesləri? Tranzaksiyalar lazımdırmı? Hansı availability və performance? |
| **Mobile system** | Platforma, offline iş, enerji, şəbəkə keyfiyyəti |
| **Embedded system** (daxili sistem) | Xüsusi hardware-i idarə edirmi? Real-time zaman zəmanətləri lazımdırmı? Paralel idarəetmə varmı? |

### Tələblərin dörd mənbə sahəsi

Ən yuxarı səviyyədə tələb və məhdudiyyətlər dörd "interfeys sahəsindən" gəlir:

- Layihə mühiti və layihənin idarəedilməsi (project management)
- Məhsulun idarəedilməsi və requirements engineering
- İcra mühiti və əməliyyat (operations)
- Alət mühiti və development

>> Arxitekt tələbləri də dəyişdirə bilər
> Bu sahələr yalnız tələb mənbəyi deyil, arxitektura ilə qarşılıqlı təsirdədir. Əgər arxitekt göstərə bilsə ki, bir-iki tələbin kiçik dəyişikliyi arxitekturanı xeyli sadələşdirir, bunu qərar verənlərlə müzakirə etmək **onun vəzifəsidir**. Arxitektura tələblərin **həyata keçirilə bilənliyini** (feasibility) əks etdirir.

## 3.3 Sərhəd şərtləri və xarici təsir amilləri

**Boundary conditions / constraints** (sərhəd şərtləri, məhdudiyyətlər) və **influencing factors** (təsir amilləri) tələblərlə birlikdə dizaynın girişidir. Amma onlar **dəyişməz həqiqət deyil**. Arxitekt:

- onların düzgün və tam yazıldığını yoxlamalı,
- hansının dizayna çox təsir etdiyini qiymətləndirməli,
- lazım gələrsə, məhdudiyyətin dəyişdirilməsi üçün qərar verənlərlə danışmalıdır.

### Amillərin növləri

Amilləri kateqoriyalara bölmək onların təsirini, nə qədər davamlı və sabit olduğunu, arxitektin onu dəyişmək imkanını qiymətləndirməyə kömək edir. Dörd böyük kateqoriya:

| Kateqoriya | İzah | Nümunələr |
| **Product-related** (məhsulla bağlı) | İstifadəçinin istəkləri | Funksional tələblər və keyfiyyət tələbləri |
| **Technical and operational** (texniki və əməliyyat) | İnfrastruktur və ətraf sistemlərdən gəlir | Proqramlaşdırma dili, mövcud API-lər, data strukturları, framework və kitabxanalar, reference architecture-lar, runtime mühitinin mövcudluğu, UI texnologiyası |
| **Organizational and political** (təşkilati və siyasi) | İşin təşkili, hüquqi və tənzimləyici tələblər. Dəyişdirmək çətindir və nadir olur | Aşağıdakı cədvələ bax |
| **Trends** (trendlər) | Bazar, metodologiya və texnologiya trendləri | Bazar: in-app purchase-lər. Texnologiya: microservices |

!img assets/images/cpsa_f/03-02-influencing-factors.webp | Şəkil 3.2. Dizayna təsir edən amillərin 4 kateqoriyası

### Təşkilati amillərin alt kateqoriyaları

| Alt kateqoriya | Nümunələr |
| Təşkilat və struktur | Müştərinin və komandanın strukturu, qərar verənlər, tərəfdaşlıqlar, məhsul satış üçündür, yoxsa daxili istifadə üçün |
| Resurslar | Cədvəl (schedule), funksional həcm, release planı, büdcə, komanda üzvləri |
| Təşkilati standartlar | Proses modeli, keyfiyyət standartları, alətlər (versiya nəzarəti və s.), test prosesi, qəbul və release prosesi |
| Hüquqi amillər | Məsuliyyət, data qorunması (məs. GDPR), sübut təqdim etmək öhdəliyi, beynəlxalq hüquqi məsələlər |

>> Praktiki nümunə
> Bank üçün sistem yazırsan: "bütün data ölkə daxilində saxlanmalıdır" hüquqi amildir və cloud seçiminə birbaşa təsir edir. "Komandada yalnız .NET bilən 4 nəfər var" resurs amilidir və texnologiya seçimini daraldır. Hər ikisi arxitektura qərarlarının girişidir.


## 3.4 Dizayn prinsipləri və heuristikalar

**Heuristics** (heuristikalar): problemi resursları səmərəli istifadə edərək həll etmək üçün metod və üsullar (məs. top-down, divide and conquer, separation of concerns).

**Architecture principles** (arxitektura prinsipləri): sınanmış əsas qaydalar, amma konkret vəziyyətdə **necə** tətbiq olunacağını demirlər. Bu baxımdan **reference architecture**-dan fərqlənirlər: reference architecture konkret strukturu göstərir.

Prinsiplərin əksəriyyətinin iki əsas məqsədi var:

- Arxitekturanın **mürəkkəbliyini azaltmaq** (reduce complexity)
- Arxitekturanın **çevikliyini və uyğunlaşa bilməsini artırmaq** (flexibility, adaptability)

### 3.4.1 Top-down və bottom-up

**Top-down** (yuxarıdan aşağı): bütöv problemdən (sistemin vizyonundan) başlayıb onu kiçik alt problemlərə bölürsən, ta ki birbaşa həll oluna bilən kiçik hissələr qalsın.

**Bottom-up** (aşağıdan yuxarı): konkret "maşından" (mövcud kitabxanalar, alt funksiyalar) başlayıb onların üzərində daha abstrakt "maşınlar" qurursan. Bütün detalları bilmədən implementasiyaya başlanır, hissələr birləşərək tam həllə çevrilir.

| | Top-down | Bottom-up |
| Başlanğıc nöqtəsi | Bütöv sistemin vizyonu | Kitabxanalar, mövcud alt funksiyalar |
| Üstünlüklər | Problemi yaxşı başa düşmək; maşın və dildən asılı deyil; detallarda itmək riski yoxdur; təmiz və uyğun interfeyslər; dizayn məhsulda görünür | Yüksək təkrar istifadə; inkremental testlərlə yüksək etibarlılıq; inkremental inteqrasiya; nəticələr tez gəlir, risklər erkən görünür |
| Çatışmazlıqlar | Kritik inteqrasiya sona qalır; mövcud hazır həllər gözdən qaça bilər; problem gec tapılarsa böyük dəyişiklik lazımdır; dizaynın düz işləyib-işləmədiyi barədə feedback gec gəlir | Bütün hissələr lazım olmaya bilər; istifadəçi tələblərindən çox texniki amillərə yönəlmə; vaxtından əvvəl optimallaşdırma (premature optimization); nəzarətsiz böyümə riski |

Bu iki yanaşma **bir-birini istisna etmir**, praktikada birlikdə istifadə olunur. Məsələn, yeni modulun strukturunu top-down qurursan, amma artıq mövcud olan ödəniş kitabxanasını bottom-up kimi "aşağıdan" inteqrasiya edirsən.

!img assets/images/cpsa_f/03-03-top-down-bottom-up.webp | Şəkil 3.3. Top-down (bölərək) və bottom-up (birləşdirərək) dizayn

### 3.4.2 İerarxik dekompozisiya (hierarchical decomposition)

Başa düşülən arxitekturanın əsas xüsusiyyəti sistemin **ierarxik şəkildə** alt sistemlərə və building block-lara bölünməsidir.

**Divide and conquer** (böl və qalib gəl): tapşırığı mürəkkəbliyi idarə oluna bilən səviyyəyə enənə qədər kiçik hissələrə bölmək. Top-down-a çox bənzəyir və nəticədə ağac (tree) şəkilli komponent strukturu yaranır. Ümumi həll müxtəlif yollarla alına bilər:

- Son alt problemin həlli elə ümumi həlldir (məs. binary tree-də axtarış).
- Qismən həllər birləşdirilib ümumi həll yaradılır.
- Qismən həllərdən meyarlara görə ən yaxşısı seçilir (optimallaşdırma problemləri).

**Decomposition principles** (dekompozisiya prinsipləri):

- **Encapsulation** (inkapsulyasiya): mürəkkəbliyi komponentin içində gizlət, komponentə **black box** kimi bax. Komponentlər bir-birinin daxili quruluşu haqqında fərziyyə etməməlidir.
- **Low coupling, high cohesion** (aşağıda ətraflı).
- Təkəri yenidən ixtira etmə, **sınanmış strukturları** təkrar istifadə et.
- **İterativ** dizayn et, prototip üzərində güclü və zəif tərəfləri qiymətləndir.
- Sistemi mümkün qədər **müstəqil** elementlərə böl və məsuliyyətləri aydın ayır.

### "As simple as possible" prinsipi

Einstein-ə aid edilən fikir: "Hər şeyi mümkün qədər sadə et, amma ondan da sadə yox." Sadə strukturlar asan başa düşülür, asan dəyişdirilir, asılılıqlar asan görünür. Şübhə olanda **daha az mürəkkəb** variantı seç. Bu prinsip "uyğunluq" (suitability) ilə bağlıdır: bəzən müəyyən mürəkkəblik həqiqətən lazımdır, bunu ayırd etmək təcrübə tələb edir.

- **KISS** (Keep it simple, stupid): mümkün qədər sadə saxla. Mənşəyi reaktiv mühərrik layihəsinə aiddir: mühərriki adi mexanik sadə alətlərlə təmir edə bilməli idi.
- **YAGNI** (You Aren't Gonna Need It): Extreme Programming (XP) prinsipi. "Gələcəkdə lazım olar" deyə əvvəlcədən böyük, amma sonra lazımsız çıxan dizayn etmə.

>> Sadəlik prinsipinin iki tələsi
> - **Gec nəzərə almaq**: arxitektura üçün vacib, amma hələ "kəskin" olmayan tələbi gecikdirmək sonradan böyük dəyişiklik xərci yaradır (məs. multi-tenancy-ni sonradan əlavə etmək).
> - **Sadə ilə "tanış"ı qarışdırmaq**: sadə həll problemi az səy və az mürəkkəbliklə həll edir. "Göz önündəki" (obvious) həll isə sadəcə məşhur olduğu və ya əvvəlki layihədə istifadə olunduğu üçün seçilir. Məs. kiçik CRUD tətbiq üçün "əvvəlki layihədə vardı" deyə Kafka + microservices seçmək.

### Separation of concerns (məsuliyyətlərin ayrılması)

Problemin fərqli aspektləri bir-birindən ayrılmalı və hər biri ayrıca həll olunmalıdır. Bu da divide and conquer-ə əsaslanır və dizaynın **bütün səviyyələrində** tətbiq olunur: sinifdən tutmuş bütöv sistemə qədər.

Xüsusilə vacib olan: **funksional (biznes) və texniki elementlərin ayrılması**. Biznes məntiqi konkret texniki implementasiyadan asılı olmamalıdır, onda hər ikisi ayrıca inkişaf edə, əvəz oluna və təkrar istifadə oluna bilər.

>> .NET nümunəsi
> Endirim hesablama qaydası `Domain` layihəsində, sadə C# sinfində olur. EF Core, SQL Server və HTTP haqqında heç nə bilmir. Data saxlanması `Infrastructure` layihəsindədir. Sabah SQL Server-dən PostgreSQL-ə keçsən, endirim qaydası dəyişmir.

**Modularity** (modulluq): sistemin müstəqil, inkapsulyasiya olunmuş building block-lara (modullara) nə dərəcədə bölündüyü. Modulluq prinsipi: sadə və **stabil əlaqələri** olan, öz-özünə kifayət edən modullar istifadə et. Separation of concerns + information hiding birlikdə modulluğu həyata keçirmək üçün istifadə olunur. Modullar black box olmalıdır.

### 3.4.3 Conceptual integrity (konseptual bütövlük)

Təkrarlanan, oxşar problemlərə **təkrarlanan, oxşar həllər** verildikdə konseptual bütövlük yaranır. Bu, sistemi başa düşməyi asanlaşdırır və **principle of least surprise** (ən az sürpriz prinsipi) ilə uyğundur: sistemin bir yerini öyrənən developer başqa yerində də eyni məntiqi görür.

Kitabın bənzətməsi: kartları qarışdırmağın çox üsulu var. Hər dəfə başqa üsul istifadə etsən, nəticə daha yaxşı olmur, amma hamısını öyrənməyə vaxt sərf edirsən və yeni oyunçuya öyrətmək çətinləşir.

Praktikada: bütün API-lərdə xətalar eyni formatda qaytarılır (məs. hamısı `ProblemDetails`), bütün modullarda logging eyni üsulla edilir, validation hər yerdə eyni kitabxana ilə aparılır.

**Diqqət**: bütövlüyü **həddən artıq** axtarmaq da zərərlidir. Detallarda fərqli olan və ya tam başqa həll tələb edən problemlərə də eyni həlli zorla tətbiq etmək olar. (Kart əvəzinə oyun fiqurları olsa, qarışdırma üsullarının çoxu işləməz.)

### 3.4.4 Expect errors (səhvləri gözlə)

Heç kim mükəmməl deyil, səhvlər olacaq. Bu fikir TDD və agile yanaşmalarda da var (məs. Scrum-da retrospektivlər davamlı təkmilləşmə üçündür). Arxitekturada:

- Qurulmuş arxitekturanı müntəzəm olaraq **məqsədlərinə qarşı yoxla**, dizayn problemlərini erkən tap.
- İşləyən sistemdə də xətalar qaçılmazdır: disk sıradan çıxır, şəbəkə kəsilir, tətbiq çökür. **Murphy's Law**: "Nə səhv gedə bilərsə, səhv gedəcək." Vacib xətalara reaksiya verə bilmək sınanmış prinsipdir.

### Postel's Law (robustness principle)

> "Be conservative in what you do, be liberal in what you accept from others."

Yəni: **göndərdiyində ciddi ol, qəbul etdiyində dözümlü ol.**

- Göndərəndə: yalnız sadə və **düzgün** mesajlar göndər ki, qarşı tərəfdə xəta ehtimalı azalsın.
- Qəbul edəndə: mesajın məqsədi və məzmunu aydındırsa, onu qəbul et. Bu, heç nəyi yoxlamamaq demək deyil: **yalnız istifadə etdiyin sahələri** yoxla.

>> .NET nümunəsi: tolerant reader
> Xarici API-dən JSON alırsan və sənə yalnız `orderId` və `amount` lazımdır. Deserializer-i elə qur ki, tanımadığı əlavə sahələrə görə xəta verməsin (System.Text.Json default olaraq naməlum sahələri onsuz da ötürür). Qarşı tərəf yeni sahə əlavə edəndə sənin sistemin sınmır. Amma özün göndərdiyin JSON həmişə sənədləşdirilmiş sxemə dəqiq uyğun olmalıdır.

### 3.4.5 Lean interfaces və information hiding

**Information hiding** (məlumatın gizlədilməsi, "secrecy principle"): David Parnas, 1970-ci illərin əvvəli. Building block-un daxili mürəkkəbliyi gizlədilir, ona black box kimi baxılır. Daxili strukturuna birbaşa giriş qadağandır, giriş yalnız **müəyyən edilmiş interfeyslər** üzərindən olur. Xaricə yalnız tapşırıq üçün **mütləq lazım olan** minimum məlumat açılır. Faydası: daxili dəyişikliklər üçün çeviklik.

C#-da ən sadə forması: sinfin sahələri `private`, xaricə yalnız lazım olan `public` metodlar. Arxitektura səviyyəsində: bir modulun cədvəllərinə başqa modul birbaşa SQL ilə girmir, yalnız onun API-si ilə işləyir.

**Interfeyslərin istifadəsi**: arxitekturanın ən vacib aspektləri **interfeyslər və building block-lar arasındakı əlaqələrdir**. Building block-lar və alt sistemlər bir-biri ilə, eləcə də xarici dünya ilə interfeyslər üzərindən əlaqə qurur. "Lean" (yığcam) interfeys az, aydın və stabil əməliyyat təqdim edir.

>> Kurrikulumdan əlavə (LG 2-9): interfeyslər haqqında bilməli olduqların
> Bu fəsildə qısa keçilib, amma LG 2-9-da var:
> - Yaxşı interfeysin xüsusiyyətləri: asan öyrənilir və istifadə olunur, səhv istifadə etmək çətindir, stabildir, implementasiyanı gizlədir, sənədləşdirilib.
> - **Daxili** (internal, öz building block-ların arasında) və **xarici** (external, sistemlə kənar sistemlər arasında) interfeyslərə fərqli yanaşmaq lazımdır: xarici interfeysi dəyişmək çox baha başa gəlir, ona görə versiyalama və uyğunluq (backward compatibility) vacibdir.
> - İmplementasiya yanaşmaları: **resource-oriented** (məs. REST, resurslar və HTTP metodları) və **service-oriented** (məs. əməliyyat/funksiya çağırışı əsaslı, SOAP, gRPC kimi).

### 3.4.6 Regular refactoring and redesign (müntəzəm refactoring)

Kitabın bənzətməsi: yeni ev ilk günlər tərtəmiz olur, amma müntəzəm səliqə-sahman və təmir olmasa, tezliklə yararsız hala düşür. Proqram da belədir: vaxt təzyiqi altında əlavə olunan funksiyalar və bug fix-lər arxitekturaya düzgün inteqrasiya olunmasa, ən yaxşı arxitektura da qısa vaxtda **deqradasiyaya uğrayır**. Sonda inkişaf xərcləri o qədər artır ki, "sıfırdan yazmaq" variantı gündəmə gəlir.

Martin Fowler-in tərifi iki formadadır:

- **Refactoring (isim)**: proqramın **müşahidə olunan davranışını dəyişmədən** daxili strukturuna edilən, onu daha başa düşülən və dəyişdirilməsi daha ucuz edən dəyişiklik.
- **Refactoring (fel)**: belə dəyişikliklər seriyası tətbiq edərək proqramı yenidən strukturlaşdırmaq, yenə davranışı dəyişmədən.

Kitabdakı nümunə: `u.getV().getW().getX().getY().getZ().doSomething()` kimi uzun zəncirlər bir sinfi bütöv siniflər şəbəkəsinə bağlayır. Həll: `U` sinfinə yeni metod əlavə edib zənciri gizlətmək. (Bu, praktikada "Law of Demeter" kimi tanınır.)

>> Yadda saxla
> Refactoring və redesign üçün vaxt **müntəzəm** ayrılmalı və layihə planında/büdcəsində **əvvəlcədən nəzərə alınmalıdır**. "Vaxt olanda edərik" yanaşması işləmir.


## 3.5 Arxitektura mərkəzli inkişaf yanaşmaları

Bu bölmə arxitektura ilə geniş yayılmış metodlar arasında körpü qurur. Siyahı tam deyil.

>> İmtahan prioriteti
> Kitab DDD, global analysis, evolutionary architecture və MDA-nı **"Side Note"** kimi işarələyir, yəni hazırkı Foundation kurrikulumunda əsas mövzu deyil. Amma kitabın 3.10 bölməsindəki LG 2-1 siyahısında bu yanaşmaların adları keçir. Məsləhət: hər birinin **əsas ideyasını və açar terminlərini** bil (ubiquitous language, bounded context, fitness function, PIM/PSM), detallara çox vaxt sərf etmə. Reference architectures bölməsi isə side note deyil.

### 3.5.1 Domain-driven design (DDD) · Side Note

DDD Eric Evans-ın təqdim etdiyi prinsip və nümunələr toplusudur. Böyük sistemləri **funksional domenlərə** görə strukturlaşdırmağa kömək edir, ona görə microservices-i başa düşmək üçün də vacibdir.

**Dizaynın əsası funksional modeldir.** Dizayna domeni strukturlaşdırmaqla başla. Domain model sırf funksional (biznes) olmalı və bütün layihədə qəbul edilməlidir. Bu model domen ekspertləri ilə developer-lər arasında ünsiyyəti yaxşılaşdırır.

**Ubiquitous language** (hər yerdə eyni dil): DDD-nin mərkəzi anlayışı. Domen ekspertlərinin istifadə etdiyi terminlər kodda, verilənlər bazasında, sənədlərdə və söhbətlərdə **eyni** istifadə olunur. Məs. biznes "Rezervasiya" deyirsə, kodda `Booking` yox, birmənalı razılaşdırılmış bir termin olmalıdır, və bu termin glossary-yə düşür.

### Domain model elementləri

| Element | Nədir | Nümunə (tur platforması) |
| **Entity** | Öz **identikliyi** (ID) və həyat dövrü olan əsas obyekt, adətən saxlanılır (persistent). İsim kimi düşün | `Booking`, `Customer` |
| **Value object** | İdentikliyi yoxdur, başqa obyektin vəziyyətini təsvir edir, **dəyişməzdir** (immutable). Value object-lərdən ibarət ola bilər, entity-dən yox | `Money(Amount, Currency)`, `DateRange` |
| **Service** | Domen prosesini ifadə edən əməliyyat, adətən öz vəziyyəti yoxdur. Giriş/çıxışı domen obyektləridir | `PricingService.CalculatePrice(...)` |
| **Aggregate** | Bir-biri ilə bağlı obyektlər qrupu, **tək root entity** var; xaricdən yalnız root-a istinad etmək olar | `Order` (root) + `OrderLine`-lar |
| **Factory** | Mürəkkəb obyekt strukturlarını yaratmağı inkapsulyasiya edir, başqa qatlara çıxışı yoxdur | `BookingFactory.Create(...)` |
| **Repository** | Obyektlərə istinad əldə etmək və persistence texnologiyasını gizlətmək üçün | `IBookingRepository` |

C#-da value object üçün `record` çox uyğundur: `public record Money(decimal Amount, string Currency);` (dəyər ilə müqayisə olunur və dəyişməzdir).

### Domeni strukturlaşdırmaq

| Əsas | Nə vaxt uyğundur |
| **Funksional obyektlərə görə** (təxminən OO dekompozisiya) | Təkrar istifadə vacibdir; biznes məntiqi mürəkkəb, geniş və ya çevikdir; komanda OO-nu yaxşı bilir |
| **İstifadəçi tranzaksiyalarına görə** (user transaction: istifadəçinin bir əməliyyatı, daxili yoxlamalar daxil) | Sadə data daxiletmə və əməliyyatlar; xarici sistemlərin inteqrasiyası; sadə biznes məntiqi; OO təcrübəsi azdır |

Hansı seçilsə də, vacib olan **dizayn bütövlüyüdür**: sistemin bütün hissələri eyni məntiqlə bölünməli və bu konsept sənədləşdirilməlidir.

### Domen növləri

- **Core domain** (əsas domen): sistemin mövcudluq səbəbi, əsas dəyəri. Mümkünsə **ən təcrübəli** developer-lər yazmalıdır. (Tur platformasında: tur axtarışı və qiymətləndirmə.)
- **Generic subdomain** (ümumi alt domen): biznes üçün vacib, amma əsas deyil, məs. faktura yaratmaq, məktub göndərmək. **Satın alına və ya outsource** edilə bilər.
- **Supporting subdomain** (köməkçi alt domen): köməkçi funksionallıq, daha az təcrübəli developer-lərə verilə bilər, amma core domain-dən **ciddi ayrılmalıdır** (məs. anti-corruption layer ilə).

### Bounded context və domenlərin inteqrasiyası

**Bounded context**: hər modelin öz konteksti var və o kontekstdə terminlər birmənalıdır. Mürəkkəb domen adətən bir neçə bounded context-dən ibarətdir. Bu anlayış **microservice-lərin ölçüsünü** (granularity) müəyyən etməyə kömək edir. Məs. "Customer" satış kontekstində bir mənadadır, mühasibat kontekstində başqa.

| İnteqrasiya üsulu | Mənası |
| **Published language** | Domenlər ortaq, açıq formatda danışır (məs. JSON, XML sxemi) |
| **Open host service** | Bir domen başqaları üçün protokol/servis təqdim edir (klassik SOA, məs. REST API) |
| **Anti-corruption layer (ACL)** | Başqa domenin servislərini **izolyasiya qatı** vasitəsilə istifadə etmək ki, onun modeli sənin modelini "çirkləndirməsin" |
| **Separate ways** | İki domen tam ayrıdır, inteqrasiya yoxdur |

>> .NET nümunəsi: anti-corruption layer
> Köhnə ERP sisteminin API-si qəribə adlar və strukturlar qaytarır. Sən `LegacyErpAdapter` sinfi yazırsan ki, ERP cavablarını öz domen modelinə (`Customer`, `Invoice`) çevirir. Domen kodun ERP-nin strukturunu heç vaxt görmür.

!img assets/images/cpsa_f/03-18-ddd-bounded-contexts.webp | Şəkil 3.4. Bounded context-lər və inteqrasiya üsulları. Qeyd: ACL adətən asılı (downstream) tərəfin sərhədində olur

### 3.5.2 Global analysis · Side Note

Arxitektura dizaynına sistemli yanaşma, əsas diqqət **təsir amillərinə**dir. İdeya: amillər bir-biri ilə qarşılıqlı təsirdə və konfliktdədir, zamanla (sənin öz qərarlarınla da) dəyişir. Ona görə onlara **bütöv şəkildə** baxmaq və bütün arxitektura qərarlarını "qlobal" vermək lazımdır ki, amillər uzlaşdırılsın.

### 3.5.3 Evolutionary architecture · Side Note

Neal Ford, Rebecca Parsons və Patrick Kua-nın "Building Evolutionary Architectures" kitabından: arxitektura **müxtəlif ölçülər üzrə inkremental, istiqamətləndirilmiş dəyişikliyi** dəstəkləməlidir. Kiçik dəyişikliklər uyğunlaşmanı asanlaşdırır. Bunun üçün **CI/CD** və build pipeline lazımdır: fitness function-lar pipeline-da işləyir.

**Beş prinsip:**

- **Last responsible moment**: qərarı **ən gec məqsədəuyğun anda** ver ki, maksimum məlumat toplansın. Tez verilib sonra düzəldilən qərarlar texniki borc (technical debt) yaradır.
- **Məsuliyyətləri domenə görə bölmək**: dəyişikliklərin çoxu domendən gəlir, ona görə domen ekspertlərinin baxışına uyğun bölgü dəyişikliyi asanlaşdırır. Buraya yüngül alətlər, data sahibliyi (data sovereignty), oxunaqlı kod və yalnız **zəruri asılılıqlar** daxildir ki, komandalar müstəqil olsun.
- **Postel's Law**: burada əlavə məna var. Bir dəfə göndərdiyin hər məlumatı qarşı tərəf "etibarlı interfeys" kimi qəbul edir. Yəni nə dərc edirsənsə, ona **müqavilə** kimi bağlanırsan. Az və dəqiq göndərmək müstəqilliyi qoruyur.
- **Testability** (test oluna bilənlik): test oluna bilən sistem daha yaxşı modulludur və dəyişiklik üçün təhlükəsizlik toru (safety net) yaradır. Interface testləri komandalar arası koordinasiya ehtiyacını göstərir.
- **Conway's Law**: proqramın strukturu təşkilatın **ünsiyyət strukturunu** əks etdirir. Arxitektura ilə təşkilat uyğun gəlmirsə, ya arxitektura, ya təşkilat dəyişməlidir.

**Fitness functions**: mənşəyi bioinformatika və evolyusion alqoritmlərdir. Arxitekturada istənilən xüsusiyyətin **lazımi dərəcədə olub-olmadığını ölçən** funksiya. Həlləri müqayisə edilə bilən edir.

- Hər istənilən xüsusiyyət üçün onu yaxşı əks etdirən **ölçülə bilən** göstərici tapmaq lazımdır, bu çətindir.
- Keyfiyyət ssenarilərinə (Fəsil 5) bənzəyir, amma fərqli olaraq bir neçə xüsusiyyəti birlikdə ölçə bilər: **holistic fitness function**.
- Müntəzəm yoxlanmalıdır: aktuallıq, tamlıq, effektivlik. Ölçmə vaxtı nəticəyə təsir edə bilər, ona görə **nə vaxt və hansı şəraitdə** ölçüldüyü də yazılmalıdır.
- Nümunələr: modulun **cyclomatic complexity**-si, komponentin **xarici asılılıqlarının sayı**.

>> .NET nümunəsi: fitness function
> CI pipeline-da NetArchTest və ya ArchUnitNET ilə test: "`Domain` layihəsi `Infrastructure`-a istinad etməməlidir". Kimsə qaydanı pozsa, build qırmızı olur. Bu, arxitektura qaydasını avtomatik yoxlayan fitness function-dır.

### 3.5.4 Model-driven architecture (MDA) · Side Note

- **MDA**: OMG-nin (Object Management Group) konsepti; tətbiqin (hissələrinin) modellərdən (məs. UML) generasiyası.
- **MDSD** (model-driven software development): modellərdən transformasiyalar vasitəsilə avtomatik kod/komponent yaratmaq. MDA əslində MDSD-nin xüsusi bir formasıdır və kitabın sözü ilə "arxitektura ilə əlaqəsi yoxdur".
- Model adətən **DSL** (domain-specific language, mətn və ya qrafik) ilə yazılır, amma DSL məcburi deyil.
- İcra olunan tətbiq iki yolla alınır: modeli virtual maşın **birbaşa interpret** edir (məs. Executable UML), və ya model bir və ya bir neçə **transformasiya** ilə koda çevrilir.
- MDA daha ciddi tələblər qoyur: DSL OMG-nin **MOF** (Meta-Object Facility) meta-modelinə uyğun olmalıdır; praktikada əsasən UML profilləri.
- **PIM** (platform-independent model, platformadan asılı olmayan model) → bir və ya bir neçə **PSM**-ə (platform-specific model) çevrilir → PSM-dən kod generasiya olunur.

| MDSD üstünlükləri | MDSD çatışmazlıqları |
| İnkişaf səmərəliliyi artır | DSL, alət, generator, platforma infrastrukturu qurmaq lazımdır |
| Domen ekspertləri daha yaxşı cəlb olunur | Model yazmaqda çox intizam tələb olunur |
| Proqram daha asan dəyişdirilir | Spesifikasiya səyi daha böyükdür |
| Arxitekturanın implementasiyası yaxşılaşır | Adətən modelin yalnız bir hissəsi avtomatik çevrilir |
| Biznes məntiqi başqa platformalara asan köçürülür | |

### 3.5.5 Reference architectures (istinad arxitekturaları)

Reference architecture konkret proqram arxitekturasının **necə görünməli olduğunu** aydın göstərir (prinsiplərdən fərqli olaraq). Kitab bu başlıq altında dörd texnika/yanaşma təsvir edir:

### Generative creation (generativ yaradılış)

Eyni və ya oxşar işlər təkrar-təkrar görülürsə, onları generatorlarla avtomatlaşdırmaq olar. Məqsəd building block-ların maksimum təkrar istifadəsidir.

- **Template-based generators**: mətn şablonu + giriş datası + qaydalar → çıxış. Nümunələr: XSLT (XML transformasiyası), Java Emitter Templates. .NET-də: T4 şablonları, Roslyn source generator-lar, `dotnet new` şablonları.
- **API-based generators**: sənədin bütün strukturu API ilə təsvir olunur (məs. PDF generasiyası; bu qeydlərin PDF-i də elə belə yaradılır).
- MDSD də generator istifadəsinin yaxşı nümunəsidir.

### Aspect orientation (aspekt yönümlülük)

Bəzi işlər kodun **çox yerində təkrarlanır**: logging, tranzaksiya idarəsi, autentifikasiya, DB girişi. Hər yerə eyni kodu kopyalamaq **DRY** (Don't Repeat Yourself) prinsipinə ziddir. Aspect orientation belə işi **bir dəfə yazıb** çox yerdə icra etməyə imkan verir.

Bu, **cross-cutting concerns** (kəsişən məsələlər, system-level concerns) üçün separation of concerns-un tətbiqidir. Onlar bütün sistemə təsir edir, adi üsulla inkapsulyasiya olunmur və konkret biznes funksiyası üçün əslində lazım deyil.

Nümunələr: logging, performance profiling, validation, session, sinxronizasiya, təhlükəsizlik, xətaların emalı, event-lər, testlər. Java-da AspectJ kimi alətlər var.

>> .NET-də cross-cutting concerns
> ASP.NET Core-da tam AOP olmasa da, eyni ideya geniş istifadə olunur: **middleware** (bütün sorğular üçün logging, exception handling), **action filter**-lər (validation, authorization), MediatR **pipeline behavior**-ları, Castle DynamicProxy ilə interceptor-lar. Biznes kodu bunlardan xəbərsizdir.

### Object orientation və procedural approaches

- **Object orientation**: real dünya anlayışlarını obyektlərlə modelləşdirmək (məs. `Car` sinfi: data + əməliyyatlar). Əsas xüsusiyyəti **classification**-dır: sinif bir dəfə təyin olunur, çox dəfə instance yaradılır, hər obyektin öz unikal identikliyi var. Association, aggregation, inheritance, interface, abstract class kimi əlaqələr sayəsində procedural yanaşmadan **daha yaxşı modullaşdırma** imkanı verir. Amma OO dili istifadə etmək avtomatik yaxşı arxitektura demək deyil, düzgün model qurmaq yenə arxitektin işidir.
- **Procedural approaches**: mürəkkəb alqoritmi təkrar istifadə olunan alt prosedurlara bölmək. Separation of concerns-un əsasını təşkil edir. C, Cobol kimi dillər; OO dillərdə də `static` metodlarla mümkündür.


## 3.6 Yaxşı dizayn texnikaları

Arxitektin əsas çətinliklərindən biri building block-lar arasındakı **asılılıqları effektiv idarə etməkdir**. Asılılıqlar həmişə pis deyil: bir sinif başqasına mesaj göndərməli, başqa alt sistemin metodunu çağırmalı ola bilər. Vacib olan dizaynları müzakirə etmək, alternativləri açıq saxlamaq və modelləri istifadəçi və müştəri ilə razılaşdırmaqdır (model reallıq deyil).

### 3.6.1 Başlanğıc vəziyyət: deqradasiyaya uğramış dizayn

Uzun müddət dəyişdirilən proqramın strukturu tədricən pozulur. İlk versiyada təmiz struktur olur, amma tələblər dəyişdikcə ilkin dizayn nəzərə alınmadan dəyişikliklər edilir və struktur tanınmaz hala gəlir. Üç əsas simptom:

| Simptom | Mənası | Nümunə |
| **Fragility** (kövrəklik) | Bir yerdə dəyişiklik **gözlənilməz** yerlərdə xətalara səbəb olur | Sifariş formasını dəyişdin, hesabat modulu çökdü |
| **Rigidity** (sərtlik) | Sadə dəyişiklik belə çətindir və çox sayda asılı komponentə toxunur | Bir sahə əlavə etmək üçün 15 layihədə dəyişiklik |
| **Low reusability** (aşağı təkrar istifadə) | Komponenti çoxlu asılılıqlara görə ayrıca götürüb istifadə etmək olmur | Email göndərmə sinfi bütün DbContext-i özü ilə "dartır" |

Aşağıdakı texnikaların hamısı bu simptomların qarşısını almaq üçündür.

!img assets/images/cpsa_f/03-04-degraded-design.webp | Şəkil 3.5. Deqradasiyaya uğramış dizaynın 3 simptomu

### 3.6.2 Loose coupling (zəif bağlılıq)

**Coupling** (bağlılıq): building block-lar arasındakı əlaqə, onun gücü və yaratdığı asılılıq. Məs. interfeys dəyişəndə onu istifadə edən bütün building block-lar dəyişməli ola bilər.

Ölçmək üçün sadə üsul: komponentlər arasındakı **əlaqələrin sayını** saymaq. Amma sayla yanaşı **növü** də vacibdir:

| Coupling növü | Nə vaxt yaranır | .NET nümunəsi |
| **Call** (çağırış) | Bir sinif başqasının metodunu birbaşa çağırır | `new SmtpEmailSender().Send(...)` |
| **Generation** (yaratma) | Bir building block digərini yaradır | Sinif öz asılılığını `new` ilə yaradır |
| **Data** | Qlobal data strukturu və ya yalnız metod parametrləri ilə ünsiyyət (daha zəif bağlılıq) | Ortaq DTO, ortaq cədvəl |
| **Execution location** (icra yeri, hardware) | Building block-lar eyni runtime-da/VM-də işləməlidir | İki komponent eyni prosesdə in-memory cache paylaşır |
| **Time** (zaman, temporal) | Çağırışların ardıcıllığı nəticəyə təsir edir | `Init()` çağırılmadan `Process()` çağırılsa xəta |
| **Inheritance** (irsiyyət) | Alt sinif valideyn sinfə bağlıdır; irsi alınan atributlar çoxaldıqca bağlılıq artır | Dərin `BaseController` iyerarxiyası |

Kurrikulum (LG 2-7) bunları belə də qruplaşdırır: struktur, zaman (chronological), data tipləri, hardware üzrə coupling.

**Məqsəd**: strukturların mürəkkəbliyini azaltmaq. Bağlılıq nə qədər zəifdirsə:

- bir building block-u başqalarına baxmadan **başa düşmək** bir o qədər asandır;
- onu başqalarına təsir etmədən **lokal dəyişmək** bir o qədər asandır.

**Nümunə: observer pattern.** Subject öz observer-ləri haqqında yalnız onu bilir ki, onlar observer interfeysini implement edir. Observer-lər istənilən vaxt əlavə/silinə bilər, tərəflərdən birinin dəyişməsi digərinə təsir etmir, hər ikisi ayrıca təkrar istifadə olunur. (.NET-də: `event`-lər, `IObservable<T>`, domain event-lər.)

### 3.6.3 High cohesion (yüksək daxili bağlılıq)

**Cohesion** latınca "bağlı olmaq" sözündəndir. Building block-un daxilindəki elementlərin **bir-biri ilə nə qədər əlaqəli** olduğunu göstərir. Loose coupling çox vaxt özü ilə yüksək cohesion gətirir.

- Cohesive sinif **bir problemi** həll edir və bir-biri ilə sıx bağlı funksiyalara malikdir.
- Building block-u başa düşmək və dəyişmək üçün lazım olan hər şey onun içindədirsə, onu başqalarına toxunmadan dəyişə bilərsən.

**Paket strukturu**: sinifləri **növünə görə** (bütün filter-lər, bütün entity-lər bir yerdə) qruplaşdırma; **sistem və alt sistemlərə görə** (funksional bütövlüyə görə) qruplaşdır.

| Aşağı cohesion (növə görə) | Yüksək cohesion (funksiyaya görə) |
| `Controllers/`, `Services/`, `Repositories/`, `Models/` | `Orders/`, `Payments/`, `Customers/` (hər birinin içində öz controller, service, repository-si) |
| "Sifariş" xüsusiyyətini dəyişmək üçün 4 qovluğa toxunursan | Dəyişiklik bir qovluqda qalır |

>> Coupling və cohesion birlikdə
> Klassik hədəf: **low coupling, high cohesion**. Modullar arasında az və zəif əlaqə, modulun içində isə güclü məntiqi bütövlük. İmtahanda bu cütlük çox tez-tez çıxır.

!img assets/images/cpsa_f/03-05-coupling-cohesion.webp | Şəkil 3.6. Pis: sıx coupling, zəif cohesion. Yaxşı: zəif coupling, yüksək cohesion

### 3.6.4 Single responsibility principle (SRP)

Robert C. Martin: **bir sinfin dəyişməsi üçün birdən çox səbəb olmamalıdır.**

- Çox məsuliyyəti olan sinif çox yerdə istifadə olunur; dəyişəndə bütün istifadəçilərlə uyğunluğu yoxlamaq çox səy tələb edir. Belə kod həm də daha böyükdür.
- SRP-yə əməl olunanda dəyişiklik sorğusunu həyata keçirmək daha az səy tələb edir.

**Yanlış şərhlər** (imtahan üçün vacib): SRP "sinfin yalnız bir public metodu olmalıdır" və ya "sinif yalnız bir iş görməlidir" demək **deyil**. Söhbət **dəyişiklik səbəbindən** gedir.

**Ümumiləşdirmə** (Ralf Westphal): sinif səviyyəsi atılır; verilmiş abstraksiya səviyyəsində funksional vahid tələblərin yalnız **bir aspektinə** cavabdeh olmalıdır. Aspekt dedikdə digərlərindən **müstəqil dəyişə bilən** xüsusiyyət nəzərdə tutulur.

Nümunə: `InvoiceService` həm faktura hesablayır, həm PDF yaradır, həm email göndərir. Mühasibat qaydası, PDF dizaynı və email provayderi üç fərqli dəyişiklik səbəbidir, deməli üç fərqli sinif olmalıdır.

### 3.6.5 Open/closed principle (OCP)

Bertrand Meyer, 1988: **modul genişlənmə üçün açıq, dəyişiklik üçün qapalı olmalıdır.**

- **Qapalı**: modulun interfeysi artıq dəyişmir, onu risksiz istifadə etmək olar.
- **Açıq**: modul problemsiz genişləndirilə bilər. Genişləndirmə modulları yalnız istənilən və mövcud davranış arasındakı **fərqi** həyata keçirir.
- Bunun üçün modul əvvəlcədən müəyyən edilmiş **extension point**-lər təqdim etməlidir.

Bu ziddiyyətin həlli **abstraksiyadır**: abstrakt baza siniflər/interfeyslər + polymorphism. Kitabdakı pis nümunəyə bənzər hal: `Draw(shape)` metodunda `if (shape.Type == Circle) ... else if (shape.Type == Square) ...` zənciri. Yeni fiqur əlavə etmək üçün bu metodu dəyişmək lazımdır, yəni o, genişlənmə üçün açıq deyil.

Daha yaxşı variant: çəkmə məntiqini fiqurun özünə köçürmək. `abstract class Shape { public abstract void Draw(); }`, `Circle` və `Square` onu override edir. Yeni `Triangle` əlavə etmək üçün mövcud kod dəyişmir.

.NET-də tez-tez rast gəlinən OCP nümunəsi: ödəniş üsulları üçün `IPaymentProvider` interfeysi; yeni provayder (məs. yeni bank) əlavə etmək yeni sinif yazmaq deməkdir, mövcud sifariş axını toxunulmaz qalır.

### 3.6.6 Dependency inversion principle (DIP)

**Birbaşa konkret asılılıqlara icazə vermə, yalnız abstraksiyalardan asılı ol.** Bu, building block-ları əvəz etməyi asanlaşdırır. Konkret asılılıqları ayırmaq üçün factory method kimi üsullar və ya dependency injection istifadə olunur. Əlavə böyük fayda: **mock-larla unit test** yazmaq asanlaşır, TDD daha real olur.

Kitabdakı ideya (öz sözlərimlə): hava proqnozunu göstərən masaüstü tətbiq Windows API-ni birbaşa çağırır. Asılılıq istiqaməti "göstəriş → Windows API"-dir, ona görə tətbiq yalnız Windows-da işləyir. Həll: arada **əməliyyat sistemi abstraksiyası** yaratmaq. Göstəriş modulu abstraksiyadan asılıdır, Windows və Linux implementasiyaları isə bu abstraksiyanı **təmin edir**. Asılılığın istiqaməti "çevrilir": artıq konkret texnologiya abstraksiyaya uyğunlaşır. Yeni platforma əlavə etmək mövcud kodu dəyişmir.

>> .NET nümunəsi
> `OrderService` birbaşa `SmtpClient` yaratmır, `IEmailSender` interfeysindən asılıdır. İnterfeys **domen/application** qatında təyin olunur, `SmtpEmailSender` və ya `SendGridEmailSender` isə **infrastructure** qatında onu implement edir. Testdə `IEmailSender`-in mock-u verilir. Bu, Clean/Onion arxitekturasının əsas ideyasıdır.

!img assets/images/cpsa_f/03-06-dependency-inversion.webp | Şəkil 3.7. DIP: əvvəl və sonra; hər iki tərəf abstraksiyadan asılıdır

### 3.6.7 Interface segregation principle (ISP)

Böyük interfeysi çox fərqli istifadəçilər istifadə edirsə, onu bir neçə **kiçik, spesifik** interfeysə bölmək faydalıdır. Bölmə meyarları:

- Semantik kontekst
- Məsuliyyət sahəsi
- İstifadəçi qrupları

Faydası: asılı istifadəçilərin sayı və deməli, dəyişikliyin "dalğa effekti" azalır; kiçik interfeysləri implement və maintain etmək asandır.

Nümunə: `IUserRepository`-də 25 metod var, amma hesabat modulu yalnız oxuyur. `IUserReader` və `IUserWriter`-ə bölürsən; hesabat modulu yalnız `IUserReader`-dən asılı olur.

### 3.6.8 Cyclic dependencies (dövri asılılıqlar)

Dövri asılılıqlar (A → B → C → A) sistemi saxlamağı və dəyişməyi çətinləşdirir və komponentləri **ayrıca təkrar istifadə etməyə** mane olur. Həmişə qarşısını almaq olmur, amma tipik həll budur:

- A-nın C tərəfindən istifadə olunan hissələrini ayrıca **abstraksiyaya** (məs. `CA` interfeysi) çıxar.
- C artıq A-dan yox, `CA`-dan asılı olur; A isə `CA`-nı implement edir (irsiyyət/realizasiya əlaqəsi). Dövr qırılır.

Bu, mahiyyətcə DIP-in tətbiqidir. .NET-də layihələr arası dövri referans compiler səviyyəsində qadağandır, amma eyni layihə daxilində namespace-lər arasında dövrlər asanlıqla yaranır; arxitektura testləri ilə yoxlamaq olar.

!img assets/images/cpsa_f/03-07-cyclic-dependency.webp | Şəkil 3.8. Dövri asılılıq və onun interface ilə qırılması

### 3.6.9 Liskov substitution principle (LSP)

Barbara Liskov-un formal tərifinin mahiyyəti: T tipinin obyektləri üçün doğru olan hər xüsusiyyət, T-nin alt tipi olan S-in obyektləri üçün də doğru olmalıdır. Sadə dillə: **baza sinfin obyekti istənilən yerdə onun alt sinfinin obyekti ilə əvəz oluna bilməli və proqram eyni cür (gözlənildiyi kimi) işləməlidir.**

Pozulursa, çox güman ki, irsiyyət generalization/specialization mənasında **səhv istifadə olunub**.

Tipik pozuntular:

- Override zamanı metodun müqaviləsini dəyişmək (məs. görünürlüyü azaltmaq, gözlənilməz exception atmaq və ya əvvəl atılan exception-ı birdən atmamaq).
- C#-da klassik nümunə: alt sinifdə `throw new NotSupportedException()` ilə baza metodu "söndürmək".

**Kvadrat-düzbucaqlı nümunəsi**: riyaziyyatda kvadrat düzbucaqlının xüsusi halıdır, ona görə `Square : Rectangle` məntiqli görünür. Amma kvadratın tərəfləri bərabər olmalıdır, ona görə `SetWidth` və `SetHeight` hər iki tərəfi eyni dəyərə qoyur. Düzbucaqlı gözləyən kod (məs. şəkil üçün çərçivə çəkən metod) əvvəl hündürlüyü, sonra eni təyin edir və nəticədə gözlənilən düzbucaqlı əvəzinə kvadrat alır. Yəni kvadrat düzbucaqlını **əvəz edə bilmir**, LSP pozulur.

>> SOLID xülasəsi
> - **S**RP: sinfin dəyişmək üçün bir səbəbi olsun.
> - **O**CP: genişlənməyə açıq, dəyişikliyə qapalı (abstraksiya + polymorphism).
> - **L**SP: alt tip baza tipi davranışını pozmadan əvəz edə bilsin.
> - **I**SP: böyük interfeys əvəzinə istifadəçiyə uyğun kiçik interfeyslər.
> - **D**IP: konkret siniflərdən yox, abstraksiyalardan asılı ol.
> Bunlara əlavə olaraq imtahanda: loose coupling, high cohesion, dövri asılılıqların aradan qaldırılması, information hiding.

!img assets/images/cpsa_f/03-08-liskov-substitution.webp | Şəkil 3.9. LSP pozuntusu: Penguin, Bird-ün yerinə işlədilə bilmir


## 3.7 Arxitektura nümunələri (architectural patterns)

**Pattern** (nümunə): müəyyən kontekstdə təkrarlanan problemə sınanmış həll. Pattern-lər çox sahədə var: design patterns, architectural patterns, analysis patterns, təşkilati patterns və s.

Kitab architectural pattern-ləri **Frank Buschmann**-ın sistemi üzrə, həll etdikləri **problemə görə** 4 kateqoriyaya bölür:

| Kateqoriya | Problem | Pattern-lər |
| **Adaptable systems** (uyğunlaşa bilən sistemlər) | Tətbiqin genişlənməsi, texnologiya və tələb dəyişikliklərinə uyğunlaşma | Dependency injection |
| **Interactive systems** (interaktiv sistemlər) | İnteraktiv (UI) sistemlərin strukturu | MVC, MVP, PAC |
| **From chaos to structure** (xaosdan struktura) | Komponent "qarışıqlığının" qarşısını almaq, böyük tapşırığı alt tapşırıqlara bölmək | Layers, Pipes and filters, Blackboard |
| **Distributed systems** (paylanmış sistemlər) | Tapşırıqların paylanması və alt sistemlərin ünsiyyəti | Broker, SOA, Modularization, Microservices |

### 3.7.1 Dependency injection (DI)

**Problem**: OO dizaynda interfeys üçün konkret instance yaratmaq lazımdır. Suallar: instance-ların **həyat dövrünü** kim idarə edir? Runtime-da **hansı konkret sinfin** yaradılacağına kim qərar verir?

**Həll**: ayrıca building block, **assembler** (bir növ "universal factory"). Runtime-da:

- `ServiceUser`-in hansı asılılıqlara (`Service` interfeysi) ehtiyacı olduğunu yoxlayır;
- meta-məlumat (konfiqurasiya) əsasında uyğun `ServiceImplementation`-ı tapır və ya yaradır;
- onu `ServiceUser`-ə **inject edir** (ötürür).

Nəticə: siniflər öz asılılıqlarını yaratmır, onlardan **ayrılır** (decoupled). DI asılılıqları **xaricə çıxarmaq** (externalize) üsuludur (LG 2-7). Java-da nümunələr: Spring, CDI. .NET-də assembler rolunu **built-in DI container** oynayır:

> `builder.Services.AddScoped<IOrderRepository, SqlOrderRepository>();`
> `public OrderService(IOrderRepository repo) { _repo = repo; }`

Burada həyat dövrü (`AddSingleton`, `AddScoped`, `AddTransient`) və konkret sinif seçimi konteynerdədir, `OrderService` isə yalnız interfeysi tanıyır.

!img assets/images/cpsa_f/03-09-dependency-injection.webp | Şəkil 3.10. Dependency injection: container obyektləri yaradır və ötürür

### 3.7.2 Model-view-controller (MVC)

**Problem**: UI tez-tez dəyişir; eyni məlumat müxtəlif pəncərələrdə müxtəlif formada göstərilməlidir; fərqli istifadəçi qrupları fərqli layout istəyir; başqa platformaya keçid bütün tətbiqi yenidən qurmağı tələb etməməlidir.

**Həll**: UI üç məsuliyyət sahəsinə bölünür:

- **Model**: adətən stabil olan biznes məntiqi və data.
- **View**: modelin görünüşləri (bir modelin bir neçə view-u ola bilər).
- **Controller**: istifadəçi hadisələrini emal edir, uyğun biznes məntiqini çağırır, view-ların yenilənməsini işə salır.

Nümunə: elektron cədvəl proqramı eyni data modelini həm cədvəl, həm diaqram kimi göstərir.

### Model-view-presenter (MVP)

MVC əsasında qurulub, amma UI ilə biznes məntiqinin (view və model) **ciddi ayrılmasına** fokuslanır. Martin Fowler 2004-də təsvir edib, rich client-lərdə istifadə olunur.

- **Model**: biznes məntiqi və view-un lazım olan bütün datası. Yalnız presenter tərəfindən idarə olunur, nə view-u, nə presenter-i tanıyır.
- **View**: çox sadə, **heç bir idarəetmə məntiqi yoxdur**. Yalnız göstərmək və istifadəçi girişini qəbul etmək.
- **Presenter**: view-u modelə bağlayır, axını idarə edir, use case-ləri toplayır; view-dan girişi alır, model metodlarını çağırır, datanı view-a yazır.

View sadə olduğu üçün asanlıqla başqası ilə əvəz olunur (başqa platforma) və presenter view-un mock-u ilə **asan test olunur**.

### Presentation-abstraction-control (PAC)

**Problem**: funksionallıq artdıqca UI mürəkkəbləşir, fərqli funksional sahələr qarışır. MVC-nin sadə bölgüsündə bütün hadisələri bir controller emal edəndə cavab vaxtı pisləşə bilər.

**Həll**: UI **ierarxik əməkdaşlıq edən "agent"lərə** bölünür. Hər agentin öz:

- **Control**: yuxarı və aşağı səviyyəli agentlərlə interfeys, öz sahəsini idarə edir;
- **Abstraction**: ümumi modelin yalnız bu agentin view-ları üçün lazım olan hissəsini lokal modelə uyğunlaşdırır;
- **Presentation**: görünüş.

Ciddi ierarxik bölgü UI daxilində **paralel emala** imkan verir, xüsusən tam model hər yerdə lazım olmayanda. Nümunə: Eclipse IDE-nin workbench-i (menyu, alətlər paneli, iş sahəsi, status bar → perspective-lər → editor-lar və view-lar, hər birinin öz menyusu). Visual Studio-nun pəncərə və alət pəncərələri strukturu da oxşar ideyadır.

### MVC vs MVP vs PAC

| | MVC | MVP | PAC |
| Əsas ideya | UI-ni model, view, controller-ə bölmək | View ilə modeli **tam** ayırmaq | UI-ni ierarxik agentlərə bölmək |
| View modeli tanıyırmı? | **Bəli**, view modeli tanıyır və datanı sinxronlaşdırır | **Xeyr** (passive view), data binding-i presenter edir | Hər agent öz lokal abstraction-ını istifadə edir |
| Model necə təqdim olunur? | İnterfeys yoxdur, controller-ə daha güclü bağlıdır, əvəz etmək çətindir | Presenter-ə **interfeys** üzərindən verilir | Agentin abstraction komponenti ümumi modelin bir hissəsini uyğunlaşdırır |
| Test oluna bilənlik | Orta | Yüksək (presenter mock view ilə test olunur) | Agentlər ayrıca, paralel emal mümkündür |
| Nümunə | Elektron cədvəl (cədvəl + diaqram) | Rich client, WinForms tətbiqləri | Eclipse IDE |

Qeyd: ASP.NET Core MVC klassik MVC-nin **web variantıdır** (controller HTTP sorğusunu qəbul edir, model hazırlayır, view render olunur); klassik masaüstü MVC-də olduğu kimi view modeli "dinləmir". İmtahanda kitabdakı klassik tərifləri yadda saxla.

!img assets/images/cpsa_f/03-10-mvc-mvp-pac.webp | Şəkil 3.11. MVC, MVP və PAC müqayisəsi

### 3.7.3 Layered architecture (qatlı arxitektura)

**Problem**: böyük sistem; bir-birinin üzərində qurulan mürəkkəb servislərin qarışığı. Yüksək və aşağı səviyyəli əməliyyatlar var, amma onları eyni abstraksiya səviyyəsində qruplaşdırmaq olar.

**Həll**: sistemi **üfüqi qatlara** bölmək. Hər qat eyni abstraksiya səviyyəsindəki əməliyyatları inkapsulyasiya edir; aşağıdan yuxarı abstraksiya artır.

- Qatlar arası əlaqə **servis** adlanan interfeyslərlə olur.
- **Yuxarı qat yalnız birbaşa altındakı qatın servislərini istifadə edir.**
- Bir neçə qatı **atlayıb** keçmək olmaz (strict/closed layers).
- Təkrar istifadə və portability üçün **qapalı qatlar** (closed layers): dəyişikliyin təsiri yalnız həmin qatda qalır.

| Üstünlüklər | Çatışmazlıqlar |
| Komponentlər arası mümkün asılılıqların sayı azalır | Qat yalnız sorğunu aşağı ötürürsə, əlavə **overhead** yaranır |
| Təkrar istifadə artır | Dəyişikliklər (məs. yeni data sahəsi) **şaquli** olaraq bütün qatlara təsir edir |
| Qatlar ixtisaslaşır (data saxlama, istifadəçi ilə əlaqə və s.) | Performans üçün qat atlamaq yeni asılılıqlar yaradır |

>> .NET nümunəsi: klassik 3 qat
> **Presentation** (ASP.NET Core controller-lər, Razor/Blazor) → **Business/Application** (servislər, biznes qaydaları) → **Data access** (EF Core, repository-lər).
> Controller birbaşa `DbContext`-ə müraciət edirsə, bu, qat atlamaqdır: bir az sürətli yazılır, amma presentation artıq data access-ə bağlanır.
> "Yeni sahə əlavə et" tapşırığı adətən entity, DTO, servis və view-a, yəni bütün qatlara toxunur: kitabdakı "şaquli təsir" budur.

!img assets/images/cpsa_f/03-11-layers.webp | Şəkil 3.12. Qatlı arxitektura: yalnız birbaşa alt qatdan istifadə; qat atlamaq pozuntudur

### Pipes and filters

**Struktur**: emal vahidləri (**filters**) data kanalları (**pipes**) ilə ardıcıl birləşdirilir. Hər filter nəticəsini növbətiyə ötürür, pipe-lar aralıq nəticələri daşıyır. Pipe-lar prosesin bu aspektlərini ayırır:

- Zaman baxımından (birbaşa və ya gecikmə ilə)
- Daşıma mexanizmi və format
- Növbəti filter-in dinamik seçimi (paralellik, yük bölgüsü, opsional filter-lər)

| Üstünlüklər | Çatışmazlıqlar |
| Filter-lər bir-birini tanımır, istənilən ardıcıllıqla birləşdirilə bilər | Emal zamanı yaranan **xəta vəziyyətlərini idarə etmək çətindir** |
| Pipe və filter-lərin yüksək təkrar istifadəsi | |

Nümunələr: **compiler** (leksik analiz → parser → kod generatoru), **rəqəmsal siqnal/şəkil emalı** (şəkil alma → rəng korreksiyası → effektlər → sıxılma). Gündəlik nümunələr: Unix `cat file | grep x | sort`, ETL prosesləri, `System.Threading.Channels` və ya TPL Dataflow ilə qurulan emal zəncirləri.

!img assets/images/cpsa_f/03-12-pipes-and-filters.webp | Şəkil 3.13. Pipes and filters

### Blackboard

Bir neçə ixtisaslaşmış alt sistem öz biliklərini birləşdirib **natamam və ya təxmini** həll yaradır (deterministik alqoritm olmayan problemlər üçün). Elementlər:

- **KnowledgeSource**-lar: problemi öz baxış bucağından təhlil edən, həll təklifini blackboard-a yazan müstəqil komponentlər;
- **Blackboard**: həll yanaşmalarını və elementlərini saxlayan mərkəzi struktur;
- **Control** komponenti: blackboard-u izləyir və lazım olanda knowledge source-ların icrasını idarə edir.

Nümunələr: şəkil emalı və tanınması, səs tanıma, sistem monitorinqi.

!img assets/images/cpsa_f/03-13-blackboard.webp | Şəkil 3.14. Blackboard. Qeyd: Control lövhəni izləyir və növbəti knowledge source-u aktivləşdirir

### 3.7.4 Paylanmış sistemlər

### Paylanmış sistemlərin çətinlikləri (LG 1-11)

Kitab bunu bank hesabı nümunəsi ilə izah edir. Ümumi hesabı olan iki həyat yoldaşı eyni anda dünyanın müxtəlif yerlərində bankomatdan pul qoyur və çıxarır; hesab məlumatı iki sinxron serverdə saxlanılır (Avropa və ABŞ), mənfi balansa düşəndə overdraft haqqı tutulur. Buradan üç əsas problem çıxır:

| Problem | Mahiyyəti |
| **Ünsiyyətin kəsilməsi** (communication failure) | Bankomat pulu qəbul edib, amma şəbəkə kəsildiyi üçün banka xəbər verə bilmir. Data uyğunsuz olur, müştəri təqsirsiz yerə haqq ödəyir. Sistem **xətalara hazır** dizayn olunmalıdır |
| **Hadisələrin zaman ardıcıllığını təyin etməyin qeyri-mümkünlüyü** | Overdraft üçün hansı əməliyyatın əvvəl olduğu vacibdir. Amma saatlar fərqlidir və eyni sürətlə işləmir, mesajların gecikməsi (latency) sabit deyil. Nəticə: paylanmış sistemdə hadisələrin **dəqiq zaman ardıcıllığını təyin etmək mümkün deyil** |
| **Split-brain** | Serverlər yox, aralarındakı **şəbəkə** kəsilir. Hər server o birinin "öldüyünü" düşünür və müstəqil işləməyə davam edir. İki fərqli "həqiqət" yaranır, sonra birləşdirmək və düzgün qərar (məs. haqq tutulmalıdırmı) vermək mümkün olmur |

Kurrikulumda əlavə olaraq: real verilənlər bazalarında **ardıcıllıq (consistency) məhdudiyyətləri**, problemdən ardıcıllıq meyarlarını çıxarmaq, hadisələrin **səbəbiyyətini** (causality) izah etmək. Praktikada bunlar idempotent əməliyyatlar, outbox pattern, eventual consistency, CAP teoremi kimi mövzulara gətirir.

### Broker

**Problem**: proqram paylanmış sistemdə işləməli, amma bu sistemdəki daimi struktur dəyişikliklərindən təsirlənməməlidir. Resurslar istənilən yerdə ola bilər; komponent üçün yalnız servisin **mövcudluğu** vacibdir, harada fiziki yerləşməsi yox (**transparency**). Komponentlər runtime-da dəyişə bilər, amma istifadəçi arxitekturanın detallarına qarışmamalıdır.

**Həll**: client-lərlə server-lər arasında **broker** komponenti, mərkəzi "kommutator":

- Hər server özünü broker-də **qeydiyyatdan keçirir** və servis interfeyslərini bildirir.
- Client sorğunu broker-ə göndərir.
- Broker uyğun server-i tapır və sorğunu ona ötürür.
- Server cavabı broker-ə qaytarır, broker isə düzgün client-ə çatdırır.

Nümunələr: CORBA, message broker-lər (RabbitMQ, Azure Service Bus) ilə qurulan inteqrasiyalar, API gateway kimi vasitəçi komponentlər (ideya baxımından).

!img assets/images/cpsa_f/03-14-broker.webp | Şəkil 3.15. Broker: client və server bir-birinin yerini bilmir

### Service-oriented architecture (SOA) · Side Note

SOA software building block-larının funksional interfeyslərini **paylanmış, təkrar istifadə olunan, zəif bağlı servislər** kimi təqdim edir, standart üsullarla çağırılır. Üç rol:

- **Service provider**: servis təqdim edir və onu directory-də qeydiyyatdan keçirir.
- **Directory service** (service registry): qeydiyyatdakı servisləri dərc edir.
- **Service consumer**: directory-də servisi axtarır, istinad alır və provider-i çağırır.

Servislərin xüsusiyyətləri:

- **Coarse-grained** interfeys: az çağırışla mürəkkəb funksionallıq. (Kitab bunu "low-granularity" adlandırır.)
- İdeal halda **stateless**, tranzaksiya baxımından **öz-özünə kifayət edən** və **idempotent** (eyni girişlə neçə dəfə çağırılsa da, eyni nəticə).
- Servis = **müqavilə xarakterli interfeys** + implementasiya. İmplementasiya müqavilənin hissəsi deyil, müqaviləyə əməl edildikcə əvəz oluna bilər.
- **Location transparency**: icazəsi olan istehlakçı servisi istənilən yerdən, istənilən vaxt çağıra bilər.

### Modularization (modullaşdırma)

Sistemin alt sistem və komponentlərə **ağlabatan dərəcədə** bölünməsi və təşkili. Məqsəd: aydın sərhədlər müəyyən edib sənədləşdirməklə mürəkkəbliyi azaltmaq.

- Bir sistemdə fərqli tapşırıqları qarışdırmaq xəta riskini artırır: məntiqi əlaqəsi olmayan yerlərdə gözlənilməz yan effektlər yaranır.
- Modullar funksionallıq və məsuliyyət **konteynerləridir**, aralarında əlaqə aydın interfeyslərlə olur.
- Modul yaradarkən qismən ziddiyyətli məqsədlər: **funksional uyğunluq, tamlıq və sadəlik**.
- **Layered architecture-dan fərqi**: modullaşdırma **şaquli** sistemlər və ayrılmış məsuliyyət sahələri yaradır (qatlar isə üfüqidir).

.NET-də bunun müasir forması **modular monolith**-dir: bir deploy vahidi, amma içində `Orders`, `Payments`, `Catalog` kimi ciddi ayrılmış modullar.

### Microservices

Paylanmış sistemlərin yaradılması və inteqrasiyası üçün vacib architectural pattern. Böyük sistem **kiçik funksional vahidlərə** bölünür, hər microservice ayrı funksional vahidi təmsil edir.

- Geniş şəkildə **ayrılmışdır** (decoupled) və **müstəqil işləyir**.
- **Ayrıca inkişaf etdirilir və bir-birindən asılı olmadan deploy olunur.**
- Bir-biri ilə **sinxron** (məs. HTTP/gRPC) və **asinxron** (məs. mesajlaşma) əlaqə qura bilər. Bu, onları **self-contained system**-lərdən (SCS) fərqləndirir: SCS-lər bir-biri ilə ideal halda danışmamalıdır.
- Ölçünü müəyyən etmək üçün DDD-nin **bounded context** anlayışı faydalıdır.

| | Layers | Modularization | Microservices | SOA (side note) |
| Bölgü istiqaməti | Üfüqi (abstraksiya səviyyəsinə görə) | Şaquli (məsuliyyətə görə) | Şaquli, funksional vahidlərə görə | Funksional servislərə görə |
| Deploy | Adətən bir vahid | Adətən bir vahid (modular monolith) və ya bir neçə | Hər servis **müstəqil** | Servislər ayrıca, çox vaxt mərkəzi infrastrukturla |
| Əsas risk | Overhead, şaquli dəyişikliklər | Modul sərhədlərinin pozulması | Paylanmış sistem mürəkkəbliyi (şəbəkə, ardıcıllıq, monitorinq) | Mərkəzi directory/ESB-dən asılılıq |

!img assets/images/cpsa_f/03-15-monolith-soa-microservices.webp | Şəkil 3.16. Modular monolith, SOA və microservices


## 3.8 Design patterns · Side Note

Architectural pattern-lər adətən komponentlərin bölünməsi və birləşdirilməsinə kömək edir, design pattern-lər isə daha çox **funksionallığın implementasiyasına**. Amma sərhəd dəqiq deyil. Ən məşhur design pattern-ləri **Gang of Four (GoF)** təsvir edib: Erich Gamma, Richard Helm, Ralph Johnson, John Vlissides.

>> İmtahan prioriteti
> Bölmə "Side Note"-dur, amma kitabın LG 2-5 siyahısında bəzi pattern-lərin adı var: **interface patterns (adapter, facade, proxy)**, **observer**, **plugin**, **combinator**, **interpreter**. Bunların hər birinin **hansı problemi həll etdiyini** bir cümlə ilə deyə bilməlisən.

| Pattern | Problem | Həll | .NET/biznes nümunəsi |
| **Adapter** (wrapper) | Mövcud modulun interfeysi sənə lazım olan interfeysə uyğun deyil | Adapter interfeysləri bir-birinə **uyğunlaşdırır** (çevirir) | Köhnə SOAP müştəri sinfini yeni `IShippingService` interfeysinə uyğunlaşdıran sinif |
| **Observer** | Komponent başqalarını kim və neçə olduğunu bilmədən xəbərdar etməlidir | Subject yalnız observer interfeysini tanıyır, observer-lər istənilən vaxt qoşulur/ayrılır | C# `event`, `IObservable<T>`, "sifariş yaradıldı" domain event-i |
| **Decorator** | Komponentə onu dəyişmədən, dinamik və şəffaf şəkildə yeni funksiya əlavə etmək | Eyni interfeysli "bükücü" obyekt çağırışı ötürür və öz işini əlavə edir; çağıran bundan xəbərsizdir | `IOrderRepository`-ni keşləyən `CachedOrderRepository` (Scrutor ilə decorate); `Stream`-i bükən `GZipStream` |
| **Proxy** | Real obyektə birbaşa giriş mümkün deyil, çətin, təhlükəli və ya səmərəsizdir (məs. paylanmış mühit, şəbəkə ünvanını kodda saxlamaq istəmirsən) | Eyni interfeysi təqdim edən əvəzedici obyekt çağırışı real obyektə ötürür | Typed `HttpClient` / gRPC client stub; EF Core lazy loading proxy-ləri |
| **Facade** | Alt sistem çoxlu texniki sinifdən ibarətdir, xarici dünyaya onların çoxu lazım deyil | Mürəkkəb alt sistem üçün **sadələşdirilmiş vahid interfeys**, asılılıqları azaldır | Ödəniş provayderinin 10 addımlı API-si üçün `PaymentFacade.Charge(order)` |
| **Bridge** | İrsiyyət iyerarxiyasında həm abstraksiyalar, həm implementasiyalar qarışır, iyerarxiya mürəkkəbləşir | Abstraksiya və implementasiya **iki ayrı iyerarxiyada** saxlanılır, müstəqil dəyişə bilir | `Notification` (abstraksiya: təcili, adi) + `IMessageSender` (implementasiya: SMS, email) |
| **State** | Obyektin davranışı vəziyyətindən asılıdır və böyük `switch` blokları yaranır | Hər vəziyyət ayrıca sinifdə; vəziyyət özü obyektə çevrilir | Sifariş: `New`, `Paid`, `Shipped`, `Cancelled` vəziyyət sinifləri |
| **Mediator** | Çox obyekt bir-biri ilə birbaşa və qarışıq əlaqədədir | Obyektlər (colleagues) birbaşa yox, **mediator** üzərindən əməkdaşlıq edir; idarəetmə bir yerdədir | Formada sahələrin bir-birinə təsirini idarə edən mediator; MediatR kitabxanası (adı buradan gəlir) |
| **Factory** (factory method) | İstifadəçi konkret sinfin konstruktorunu çağırmaqla ona bağlanmasın | Obyekt superclass-da təyin olunmuş **factory method** ilə yaradılır; konkret sinif alt siniflərdə seçilir | `IDbConnectionFactory.Create()`; `ILoggerFactory.CreateLogger()` |
| **Interpreter** | Domendə təkrarlanan ifadələr (riyazi, məntiqi, SQL kimi) | İfadələr iyerarxik ağaca (composition) yığılır, hər ifadə özünü interpret edir; client **context** ötürür | Endirim qaydaları üçün kiçik qayda dili; .NET `Expression` ağacları |
| **Plugin** | Komponentin davranışını onu dəyişmədən genişləndirmək | Komponent **extension point** və interfeys təqdim edir, plugin-lər runtime-da yüklənir. Plugin komponenti tanıyır, komponent plugin-i yox (**dependency inversion**) | Visual Studio extension-ları; `AssemblyLoadContext` ilə DLL yükləyən sistem |
| **Combinator** | Bir neçə eyni tipli sadə əməliyyatı birləşdirib eyni tipli mürəkkəb əməliyyat yaratmaq | Məs. "and" kombinatoru iki validasiyanı birləşdirir | "Yaşı 18+" **və** "sürücülük dərsini bitirib" = "imtahana buraxıla bilər" validasiyası; LINQ və Specification pattern |

>> Facade vs Adapter vs Proxy (tez qarışdırılır)
> - **Adapter**: interfeysi **dəyişdirir** (uyğunsuzu uyğun edir).
> - **Facade**: interfeysi **sadələşdirir** (çox sinif əvəzinə bir giriş nöqtəsi).
> - **Proxy**: **eyni** interfeysi saxlayır, girişi idarə edir (uzaq obyekt, keş, icazə, lazy loading).
> - **Decorator**: **eyni** interfeysi saxlayır, **funksiya əlavə edir**.

!img assets/images/cpsa_f/03-16-design-patterns.webp | Şəkil 3.17. Adapter, Facade, Proxy və Decorator fərqi


## 3.9 Deployment və əməliyyat (operations)

Proqramı yazmaq kifayət deyil, onu istifadəçiyə **çatdırmaq** (deployment) və **işlək saxlamaq** (operations: monitorinq və s.) lazımdır. Arxitekt bunları əsaslı başa düşməlidir, çünki:

- arxitektura qərarları deployment və operations-a böyük təsir edir və əksinə, oradan məhdudiyyətlər gəlir;
- deployment və operations proqramın **hiss olunan keyfiyyətinə** təsir edir.

Kitabın nümunəsinə bənzər: tələb "xəta bir həftə ərzində düzəldilib çatdırılmalıdır"-dırsa, dizayn ildə bir dəfə disklə yeniləmə nəzərdə tuta bilməz.

### 3.9.1 Deployment

**Software deployment**: yeni və ya yenilənmiş proqramın istifadəçiyə təqdim olunması prosesi. Addımlar layihədən asılı dəyişir. Tipik cloud web tətbiqi üçün:

| Addım | Nə olur | Azure DevOps / GitHub Actions-da |
| **Unit tests** | Dəyişdirilmiş hissənin düzgünlüyü yoxlanılır | `dotnet test` |
| **Build** | Mənbə kodu çatdırılacaq artefakta çevrilir (compile) | `dotnet publish`, Docker image |
| **Deploy to staging** | Artefakt digər hissələrlə işləyə biləcəyi mühitə qoyulur | Azure App Service staging slot |
| **Acceptance and integration tests** | Artefaktın digər hissələr və mühitlə birlikdə işlədiyi yoxlanılır | API/UI testləri staging üzərində |
| **Productive deployment** | Yeni proqram son istifadəçiyə təqdim olunur | Slot swap, prod-a deploy |

**Nə vaxt deploy etməli?** Variantlar:

- Hər funksiya tam hazır və test olunan kimi;
- Bir neçə funksiyanı qruplaşdırıb seçilmiş vaxtda birlikdə;
- Müəyyən vaxtlarda o ana qədər hazır olan hər şeyi.

Strategiya tapşırığa görə seçilir.

### Deployment-in əsas konseptləri (LG 2-10)

Deployment etibarlı olmalı və qeyri-stabillik yaratmamalıdır. Beş əsas anlayış:

- **Automation** (avtomatlaşdırma): deployment təkrarlanan və az dəyişən işdir. Avtomatlaşdırma səyi və **insan xətasını** azaldır və repeatable build-lərin şərtidir.
- **Repeatable builds** (təkrarlana bilən build-lər): eyni mənbə kodundan həmişə **eyni artefakt** alınır. Etibarlılığı və şəffaflığı artırır, xətaları etibarlı şəkildə təkrar yaratmağa imkan verir, sistemə etimadı artırır.
- **Consistent environments / immutable infrastructure** (ardıcıl mühitlər, dəyişməz infrastruktur): build mühiti hər dəfə eyni olmalıdır. Mühit əl ilə "düzəldilmir", yenisi yaradılır. Konteynerləşmə (Docker) və virtuallaşdırma bunu asanlaşdırır. (Azure-da: Bicep/Terraform ilə infrastructure as code.)
- **Version control** (versiya nəzarəti): eyni nəticə üçün giriş də təkrarlanan olmalıdır, ona görə mənbə kodu və deployment-də iştirak edən hər şey (konfiqurasiya, skriptlər) versiya nəzarətində saxlanılır.
- **Withdrawal of releases** (release-in geri çəkilməsi, rollback): xəta olanda əvvəlki işlək vəziyyəti **asanlıqla bərpa** etmək mümkün olmalıdır.

!img assets/images/cpsa_f/03-17-deployment-pipeline.webp | Şəkil 3.18. Deployment pipeline və əsas prinsiplər. Rollback prod-u əvvəlki işlək versiyaya qaytarır

### 3.9.2 Operations (əməliyyat)

İqtisadi tərifə əsaslanır: istehsal vasitələrini daimi birləşdirərək mal və xidmətə ehtiyacı ödəyən təşkilati vahid. Proqram sahəsində xidməti proqram göstərir, şirkətin işi onu müştəri üçün **istifadəyə yararlı saxlamaqdır**. Məsuliyyət ayrıca operations komandasında, development komandasında və ya müştəridə ola bilər.

Stabil əməliyyat üçün adətən lazımdır:

- **Monitoring**: nasazlıqları aşkar etmək (Azure Monitor, Application Insights);
- **Troubleshooting**: nasazlıqları aradan qaldırmaq;
- **Scaling** (miqyaslama): yük altında da servisin əlçatanlığı üçün kifayət qədər resurs təmin etmək.

Deployment da qismən əməliyyat fəaliyyətidir.

### 3.9.3 DevOps · Side Note

**DevOps** = development + operations. Mənşəyi **"shift left"** trendinə aiddir: fəaliyyətləri inkişaf prosesində **daha erkən** etmək ki, funksionallıq və keyfiyyət haqqında feedback tez gəlsin. Məqsəd: proqramı tez-tez və erkən son istifadəçiyə çatdırıb istifadəçi feedback-i və əməliyyat təcrübəsi toplamaq. DevOps ilk növbədə **mədəniyyət** (cultural phenomenon) kimi başa düşülməlidir, alət yox.

Beş praktika:

| Praktika | Mənası |
| **Continuous integration (CI)** | Dəyişikliklər davamlı birləşdirilir və inteqrasiya olunur |
| **Continuous delivery** | Proqram **istənilən an** çatdırılmağa hazır vəziyyətdədir (prod-a çıxış hələ qərarla ola bilər) |
| **Continuous deployment** | Continuous delivery-nin davamı: dəyişikliklər **avtomatik** olaraq müntəzəm prod-a çıxır |
| **Automated builds** | Commit olunmuş dəyişikliklər avtomatik çatdırıla bilən artefaktlara çevrilir |
| **Automated testing** | Avtomatik build-in artefaktlarının düzgün və istənilən keyfiyyətdə işlədiyini yoxlayır |

Bu praktikalar **avtomatlaşdırılmış deployment pipeline** ilə birləşir: ideal halda developer-in dəyişikliyi əlavə əl işi olmadan çatdırılır. Build, deploy və ya test uğursuz olarsa, pipeline **dayanır**. Əlavə meyarlar **quality gate** kimi təyin oluna bilər (məs. test coverage, statik analiz nəticələri); şərt ödənməsə, proqram çatdırılmır və komanda xəbərdar edilir.

>> Continuous delivery vs continuous deployment
> Tez qarışdırılır: **delivery** = hər an prod-a çıxmağa **hazırdır**; **deployment** = avtomatik **çıxır**. Deployment delivery-nin genişlənməsidir.

## 3.10 Biliyini yoxla (öyrənmə məqsədləri)

Kitabın bu bölməsi sual deyil, kurrikulumdan fəslə aid öyrənmə məqsədlərinin (LG 1-11, LG 2-1 … LG 2-10) ətraflı siyahısıdır. Ən vacib nöqtələr, öz sözlərimlə:

- **LG 2-2**: black box və white box anlayışlarını izah et; addım-addım dəqiqləşdirmə (stepwise refinement, hierarchical decomposition); building block, runtime və deployment view-larını dizayn et; dizayn qərarlarının **risklərini** tap; **funksional və texniki komponentləri ayır** və bunu əsaslandır.
- **LG 2-3**: öz qərarlarının da **yeni tələblər yarada biləcəyini** anla; təşkilat strukturunun building block strukturuna təsirini (Conway) bil.
- **LG 2-4**: cross-cutting konseptlərin mənasını izah et və onların qarşılıqlı asılılıqlarını qiymətləndir (bu mövzu Fəsil 4-də daha ətraflı keçilir).
- **LG 2-5**: **layers, pipes and filters, microservices, dependency injection**-ı bil və tətbiq et; digərlərinin (blackboard, broker, combinator, interpreter, observer, MVC, MVP, adapter/facade/proxy, plugin, SOA) mənasını bil.
- **LG 2-6**: abstraksiya, modullaşdırma (information hiding, coupling/cohesion, SoC, SOLID), konseptual bütövlük (least surprise), sadəlik (KISS, YAGNI), səhvləri gözləmək (Postel).
- **LG 2-7**: coupling növlərini sadala, nəticələrini və azaltma yollarını bil, asılılıqları DI ilə xaricə çıxar.
- **LG 2-8**: keyfiyyət tələblərinin (performans, availability, maintainability, **enerji səmərəliliyi**) dizayna güclü təsirini və həllər arasındakı qarşılıqlı təsir və riskləri bil.

Kitabdakı tapşırıq və suallar burada təkrarlanmır; onları kitabın özündən işlə.


## Fəsil 3 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| abstraction level | abstraksiya səviyyəsi | Tələblər → üslub/infrastruktur → funksional/texniki arxitektura → implementasiya |
| iterative / incremental | iterativ / inkremental | Feedback ilə təkrar baxmaq / kiçik addımlarla irəliləmək |
| boundary condition (constraint) | sərhəd şərti, məhdudiyyət | Dizayn azadlığını məhdudlaşdıran amil, amma dəyişdirilə bilər |
| influencing factor | təsir amili | Product, technical, organizational, trends |
| top-down / bottom-up | yuxarıdan aşağı / aşağıdan yuxarı | Vizyondan bölmək / mövcud hissələrdən qurmaq |
| divide and conquer | böl və qalib gəl | Problemi idarə olunan hissələrə bölmək |
| hierarchical decomposition | ierarxik dekompozisiya | Sistemi ağac şəkilli building block-lara bölmək |
| KISS / YAGNI | sadə saxla / lazım olmayacaq | Sadəlik prinsipləri; YAGNI XP-dən gəlir |
| separation of concerns | məsuliyyətlərin ayrılması | Fərqli aspektləri ayrıca həll etmək; funksional vs texniki |
| conceptual integrity | konseptual bütövlük | Oxşar problemlərə oxşar həllər, least surprise |
| principle of least surprise | ən az sürpriz prinsipi | Sistem gözlənildiyi kimi davranır |
| Postel's Law (robustness principle) | möhkəmlik prinsipi | Göndərəndə ciddi, qəbul edəndə dözümlü ol |
| information hiding | məlumatın gizlədilməsi | Parnas; black box, yalnız lazımi minimum açılır |
| refactoring | refactoring | Davranışı dəyişmədən daxili strukturu yaxşılaşdırmaq |
| ubiquitous language | ortaq (hər yerdə eyni) dil | DDD: domen terminləri kodda da eynidir |
| bounded context | məhdud kontekst | Modelin etibarlı olduğu sərhəd; microservice ölçüsü üçün |
| anti-corruption layer | korrupsiyaya qarşı qat | Başqa domenin modelini izolyasiya edən qat |
| fitness function | uyğunluq funksiyası | Arxitektura xüsusiyyətini avtomatik ölçən funksiya |
| last responsible moment | ən gec məsuliyyətli an | Qərarı maksimum məlumatla, ən gec ağlabatan anda vermək |
| Conway's Law | Conway qanunu | Sistem strukturu təşkilatın ünsiyyət strukturunu əks etdirir |
| PIM / PSM | platformadan asılı olmayan / platformaya xas model | MDA-da modeldən koda transformasiya |
| cross-cutting concern | kəsişən məsələ | Logging, security kimi bütün sistemə aid iş; AOP ilə həll |
| coupling / cohesion | bağlılıq / daxili bağlılıq | Hədəf: low coupling, high cohesion |
| fragility / rigidity | kövrəklik / sərtlik | Deqradasiya olunmuş dizaynın simptomları (+ aşağı reusability) |
| SRP / OCP / LSP / ISP / DIP | SOLID prinsipləri | Bir dəyişiklik səbəbi / açıq-qapalı / əvəzolunma / kiçik interfeyslər / abstraksiyadan asılılıq |
| cyclic dependency | dövri asılılıq | Abstraksiya çıxarmaqla qırılır |
| dependency injection (assembler) | asılılığın ötürülməsi | Asılılıqları xaricdən verən "universal factory" |
| layered architecture | qatlı arxitektura | Yuxarı qat yalnız birbaşa altındakını istifadə edir |
| pipes and filters | borular və filtrlər | Ardıcıl emal; filtrlər bir-birini tanımır |
| broker | vasitəçi | Client və server arasında mərkəzi kommutator, location transparency |
| split-brain | "parçalanmış beyin" | Şəbəkə kəsilir, hər node müstəqil işləyir, iki həqiqət yaranır |
| idempotent | idempotent | Eyni girişlə təkrar çağırış eyni nəticəni verir |
| repeatable build | təkrarlana bilən build | Eyni koddan eyni artefakt |
| immutable infrastructure | dəyişməz infrastruktur | Mühit dəyişdirilmir, yenisi yaradılır |
| continuous delivery / deployment | davamlı çatdırılma / yerləşdirmə | Hər an hazır / avtomatik prod-a çıxış |
| quality gate | keyfiyyət qapısı | Pipeline-da keçid şərti |

## İmtahan üçün vacib

>> Fəsil 3: təkrar üçün qısa siyahı
> - Dizayn prosesi **iterativ və inkrementaldır**, iki ölçüdə gedir: abstraksiya səviyyələri (top-down/bottom-up) və 4 fəaliyyət (təhlil, view/konsept hazırlamaq, qiymətləndirmə, implementasiyanı dəstəkləmək). Fəaliyyətlərin **sabit ardıcıllığı yoxdur**.
> - Arxitekt səviyyə dəyişdikcə **fərqli stakeholder-lərlə** danışır; qərar verə bilmirsə, çox güman tələb çatışmır.
> - Təsir amilləri: **product-related, technical/operational, organizational/political, trends**. Onlar dəyişməz deyil; arxitektura tələblərin həyata keçirilə bilənliyini göstərir və arxitekt tələb dəyişikliyini təklif edə bilər.
> - Top-down: problemi yaxşı anlayırsan, amma inteqrasiya və feedback gecdir. Bottom-up: tez nəticə və təkrar istifadə, amma premature optimization və nəzarətsiz böyümə riski. İkisi birlikdə istifadə olunur.
> - **KISS, YAGNI**; sadəliyin tələləri: vacib tələbi gec nəzərə almaq və "tanış" həlli "sadə" həll sanmaq.
> - **Separation of concerns**: xüsusən funksional və texniki hissələri ayır. SoC + information hiding = modulluq.
> - **Conceptual integrity** → principle of least surprise; amma həddən artıq bütövlük də zərərlidir.
> - **Postel's Law**: göndərəndə ciddi, qəbul edəndə dözümlü (yalnız istifadə etdiyin sahələri yoxla).
> - **Information hiding** (Parnas): black box, yalnız lazımi minimum interfeys ilə açılır.
> - Refactoring: **müşahidə olunan davranış dəyişmir**; buna müntəzəm vaxt planlaşdırılmalıdır.
> - Deqradasiya simptomları: **fragility, rigidity, low reusability**.

>> Fəsil 3: təkrar üçün qısa siyahı (davamı)
> - Coupling növləri: call, generation, data, execution location (hardware), time (temporal), inheritance. Hədəf: **low coupling, high cohesion**; paketləri növə görə yox, funksiyaya görə qruplaşdır.
> - SRP = **bir dəyişiklik səbəbi** (bir metod və ya bir iş deyil!). OCP = abstraksiya ilə genişlənməyə açıq, dəyişikliyə qapalı. LSP = alt sinif baza sinfi pozmadan əvəz edir (kvadrat-düzbucaqlı). ISP = kiçik interfeyslər. DIP = abstraksiyalardan asılı ol.
> - Dövri asılılıq: istifadə olunan hissəni **abstraksiyaya çıxararaq** qırılır.
> - Buschmann kateqoriyaları: adaptable (DI), interactive (MVC, MVP, PAC), chaos to structure (layers, pipes and filters, blackboard), distributed (broker, SOA, modularization, microservices).
> - DI: **assembler** asılılıqları runtime-da inject edir; həyat dövrü və konkret sinif seçimi xaricdədir.
> - MVC-də view modeli tanıyır; MVP-də view **passive**-dir və modeli tanımır, presenter hər şeyi idarə edir, test asandır. PAC: ierarxik agentlər.
> - Layers: yuxarı qat yalnız birbaşa altındakını istifadə edir; mənfi cəhətlər: overhead və şaquli dəyişikliklər. Pipes and filters: yüksək təkrar istifadə, amma **xəta idarəsi çətindir**.
> - Paylanmış sistemlər: ünsiyyət kəsilməsi, hadisələrin **dəqiq zaman ardıcıllığını təyin etmək mümkün deyil**, **split-brain**.
> - Microservices: müstəqil inkişaf və **müstəqil deploy**, sinxron və asinxron ünsiyyət; SCS-lər isə bir-biri ilə danışmır. Modularization şaquli, layers üfüqi bölgüdür.
> - Deployment konseptləri: **automation, repeatable builds, consistent environment/immutable infrastructure, version control, release-in geri çəkilməsi**.
> - Side note-lar (DDD, evolutionary, MDA, SOA, design patterns, DevOps) üçün yalnız əsas terminləri bil: ubiquitous language, bounded context, fitness function, PIM/PSM, SOA-nın 3 rolu, adapter/facade/proxy fərqi, CI/CD.
