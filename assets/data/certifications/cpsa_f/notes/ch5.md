# Fəsil 5: Arxitektura və keyfiyyət (Software Architectures and Quality)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> Bu fəsil nə haqqındadır?
> Arxitektura "yaxşıdır" deyəndə nəyə görə yaxşıdır? Bu fəsil keyfiyyəti ölçülə bilən hala gətirməyi öyrədir: keyfiyyət modelləri (ISO 25010), keyfiyyət tələblərini **scenario** və **quality tree** ilə dəqiqləşdirmək, arxitekturanı keyfiyyətcə (ATAM) və kəmiyyətcə (metrics) qiymətləndirmək. İmtahanda bu fəsildən suallar çox olur: xüsusən quality scenario-nun hissələri, quality tree, trade-off və Goodhart's Law.

## 5.0 Giriş: architecture analysis nədir?

**Architecture analysis** (arxitektura analizi) sistemin strukturlarını və konsepsiyalarını yoxlayıb, proqramın keyfiyyətinin **məlum tələblərə nə dərəcədə cavab verdiyini** qiymətləndirmək deməkdir. Nəticədə sən komponentləri və onların asılılıqlarını görürsən, riskləri üzə çıxarırsan və keyfiyyəti yaxşılaşdırmaq üçün tədbirlər çıxarırsan.

Keyfiyyəti təmin etməyin başqa yolları da var: code review, architecture review, data və proses analizi, testlər (performance, load, stress). Kitab bunlara bu fəsildə toxunmur, diqqət arxitektura analizindədir.

Bir neçə əsas fikir:

- Analiz **istənilən vaxt** edilə bilər, yalnız layihənin sonunda yox. Nə qədər tez, o qədər ucuz.
- Pis arxitekturanı sonradan düzəltmək çox baha başa gəlir. Analiz xüsusən **dəyişdirilə bilmə** (changeability) və keyfiyyət tələblərinin ödənməsi ilə bağlı riskləri erkən göstərir.
- **Avtomatik alətlər** vaxt qazandırır, amma əsasən **kod analizi** üçün yararlıdır. Onları yeganə və kifayət edən həll kimi görmək olmaz.

Kitabdakı Fig. 5–1 analizi arxitektin iş dövrünə (architecture business cycle) bağlayır: tələbləri aydınlaşdır → dizayn et → qərar ver → kommunikasiya et → implementasiyanı izlə → **qiymətləndir**. "Qiymətləndir" addımının içində üç iş var: **analiz et, sənədləşdir, qiymətləndir**.

!img assets/images/cpsa_f/05-01-analysis-in-cycle.webp | Şəkil 5.1. Analizin dizayn dövründəki yeri: keyfiyyət və kəmiyyət yanaşmaları

## 5.1 Kurrikulumla əlaqə

| LG | Mövzu | Sadə dillə |
| LG 4-1 | Quality models və quality characteristics | ISO 25010 nədir, keyfiyyət xüsusiyyətləri bir-birinə necə təsir edir |
| LG 4-2 | Keyfiyyət tələblərini aydınlaşdırmaq | Scenario və quality tree yaratmaq, keyfiyyət tələbi yazmaq |
| LG 4-3 | Keyfiyyətcə (qualitative) analiz | ATAM kimi metodlar, kiçik sistemi analiz etmək, məlumat mənbələri |
| LG 4-4 | Kəmiyyətcə (quantitative) qiymətləndirmə | Metrikalar (LOC, cyclomatic complexity), Goodhart's Law |


## 5.2 Arxitekturanı qiymətləndirmək (Evaluating software architectures)

Layihədə iki növ "şey" qiymətləndirilə bilər:

- **Processes** (proseslər): məsələn, development və ya operating (istismar) prosesi
- **Artifacts** (artefaktlar): tələblər, source code, digər sənədlər

Bəzi artefaktlar (məsələn, kod) **rəqəmlə** ölçülə bilər, bu **quantitative** (kəmiyyət) qiymətləndirmədir. Rəqəmlə ölçülə bilməyənlər isə xüsusiyyətlərinə görə qiymətləndirilir, bu **qualitative** (keyfiyyət) qiymətləndirmədir.

| | Qualitative evaluation | Quantitative evaluation |
| Nəyə baxır | Arxitekturanın keyfiyyət tələblərinə uyğunluğu, qərarlar, risklər | Artefaktların ölçülə bilən göstəriciləri |
| Necə | Müzakirə, scenario, quality tree, ATAM | Metrikalar, statik analiz, compliance check |
| Mənbələr | Tələblər, quality tree, scenario-lar, arxitektura və dizayn modelləri, kod, metrikalar | Əsasən source code, repository, issue tracker |
| Nümunə | "Ödəniş servisi çökəndə sifariş qəbulu davam edirmi?" | "OrderService sinfinin cyclomatic complexity-si 38-dir" |

## 5.2.1 Qualitative evaluation

Keyfiyyəti qiymətləndirmək üçün müxtəlif **quality models** (keyfiyyət modelləri) var. Onlar qiymətləndirmənin bazasıdır, çünki layihənin keyfiyyət tələblərini sistemli şəkildə qruplaşdırırlar. Keyfiyyət modelinin işi: "keyfiyyət" kimi mücərrəd anlayışı **detallar və xüsusiyyətlər** vasitəsilə ölçülə bilən hala gətirmək.

### ISO/IEC 9126 → ISO/IEC 25010

- Köhnə standart **ISO/IEC 9126** keyfiyyəti belə təyin edirdi: məhsulun müəyyən edilmiş və nəzərdə tutulan tələbləri ödəməyə yararlılığı ilə bağlı bütün xüsusiyyətlərinin məcmusu.
- Onun yerini **ISO/IEC 25000** seriyası (**SQuaRE**: Systems and Software Quality Requirements and Evaluation) aldı. Keyfiyyət modeli bu seriyanın **ISO/IEC 25010** hissəsindədir.
- 9126-dakı 6 əsas xüsusiyyətə **security** və **compatibility** əlavə olundu, bəzi xüsusiyyətlərin adı dəyişdi, yeni sub-characteristics gəldi. Nəticədə **8 əsas xüsusiyyət** var.

Keyfiyyət davamlı təmin edilməlidir: review, unit və regression testlər, arxitektura analizi birlikdə.

### ISO 25010: 8 əsas keyfiyyət xüsusiyyəti

Kitab hər xüsusiyyəti bir sual kimi təqdim edir. Bu, praktikada çox faydalıdır: stakeholder ilə danışanda ISO tərifini yox, sualı verirsən.

| Characteristic | Əsas sual (öz sözlərimlə) | Web mağaza nümunəsi |
| **Functional suitability** (funksional uyğunluq) | Proqram tələb olunan bütün funksiyaları düzgün və yerində edirmi? | Endirim kodu səbətin cəmini düzgün hesablayır |
| **Reliability** (etibarlılıq) | Müəyyən şəraitdə, müəyyən müddət ərzində işini eyni səviyyədə görə bilirmi? | Ödəniş provayderi cavab verməyəndə sifariş itmir, sonra yenidən cəhd edilir |
| **Usability** (istifadə rahatlığı) | Öyrənmək və istifadə etmək asandırmı, cəlbedicidirmi? | Yeni istifadəçi 3 klikdə sifariş verə bilir |
| **Performance efficiency** (səmərəlilik) | Cavab vaxtı, resurs və yaddaş baxımından nə qədər qənaətcildir? | "Black Friday"də axtarış 1 saniyədən tez cavab verir |
| **Security** (təhlükəsizlik) | Səlahiyyəti olmayan məlumatı oxuya və ya dəyişə bilirmi? Səlahiyyətli hər kəs ona çatırmı? | Müştəri başqasının sifarişini URL-də ID dəyişməklə görə bilmir |
| **Compatibility** (uyğunluq) | Başqa sistemlərlə məlumat mübadiləsi edə və eyni mühiti paylaşa bilirmi? | Mağaza 1C/Logo ERP ilə stok məlumatı mübadiləsi edir |
| **Maintainability** (saxlanıla bilmə) | Səhv düzəltmək, yaxşılaşdırmaq, dəyişikliyə uyğunlaşdırmaq nə qədər əmək tələb edir? Yan təsir olmadan dəyişmək olurmu? | Yeni çatdırılma üsulu əlavə etmək digər modulları sındırmır |
| **Portability** (daşına bilmə) | Başqa hardware/software mühitində işləyə bilirmi? | Tətbiq Windows IIS-dən Linux konteynerə (Docker) köçürülə bilir |

!img assets/images/cpsa_f/05-02-iso25010.webp | Şəkil 5.2. ISO/IEC 25010 (2011) keyfiyyət modeli, bəzi alt xüsusiyyətlərlə

### Sub-characteristics (alt xüsusiyyətlər)

Hər əsas xüsusiyyət alt xüsusiyyətlərə bölünür. İmtahanda alt xüsusiyyətin hansı əsas xüsusiyyətə aid olduğu soruşula bilər, ona görə bu cədvəli yadda saxla:

| Əsas xüsusiyyət | Alt xüsusiyyətlər |
| Functional suitability | completeness (tamlıq), correctness (düzgünlük), appropriateness (məqsədəuyğunluq) |
| Reliability | maturity (yetkinlik), fault tolerance (xətaya dözümlülük), recoverability (bərpa oluna bilmə), availability (əlçatanlıq) |
| Usability | appropriateness recognizability, operability, learnability, UI aesthetics, accessibility, user error protection |
| Performance efficiency | time behavior (vaxt davranışı), resource utilization (resurs istifadəsi), capacity (tutum) |
| Security | confidentiality (məxfilik), integrity (bütövlük), non-repudiation (inkar edilməzlik), accountability (hesabatlılıq), authenticity (həqiqilik) |
| Compatibility | coexistence (birgə mövcudluq), interoperability (qarşılıqlı işləmə) |
| Maintainability | modularity, reusability, analyzability, modifiability, testability |
| Portability | adaptability, installability, replaceability |

>> Çaşdıran məqamlar
> **Availability** ISO 25010-da ayrıca əsas xüsusiyyət deyil, **Reliability**-nin alt xüsusiyyətidir. **Testability** isə **Maintainability**-nin altındadır. **Interoperability** Compatibility-yə aiddir, Portability-yə yox.
> Kitab ISO 25010-un 2011-ci il versiyasına əsaslanır. 2023-cü ildə standartın yenilənmiş versiyası çıxıb (bəzi adlar dəyişib, məsələn, Usability əvəzinə "interaction capability", əlavə "safety"). İmtahan üçün iSAQB-nin hazırkı kurrikulumunun istinad etdiyi versiyaya bax; kitabdakı 8 xüsusiyyəti bilmək əsasdır.

### Əlavə keyfiyyət xüsusiyyətləri: scalability

ISO siyahısı tam deyil. Stakeholder üçün vacib olan başqa xüsusiyyətlər də ola bilər. Ən çox rast gəlinəni **scalability** (miqyaslana bilmə): artan yükə hardware və software-in uyğunlaşa bilməsi.

| Növ | Nə edirsən | .NET/Azure nümunəsi |
| **Vertical scaling** (scale up) | Sistemi daha güclüsü ilə əvəz edirsən | App Service planını S1-dən P2v3-ə qaldırmaq, SQL Server-ə daha çox CPU/RAM |
| **Horizontal scaling** (scale out) | Əlavə resurs (server, instance) qoşursan | App Service-də instance sayını 2-dən 6-ya çıxarmaq, load balancer arxasında |

Vacib qayda: keyfiyyət xüsusiyyətləri çox vaxt "özlüyündə aydın" sayılır, amma **açıq (explicit) yazılmalıdır**. Yalnız sənədləşdirilmiş xüsusiyyət üzərində işləmək, yoxlamaq və şəffaflıq yaratmaq olar. Sistemin keyfiyyətinə görə məsuliyyət arxitektin üzərində olduğu üçün, arxitekt konkret və açıq keyfiyyət tələbləri **özü tələb etməli** və ya mövcudları yenidən işləməlidir.

## Keyfiyyət xüsusiyyətlərinin bir-birinə təsiri (trade-offs)

Keyfiyyət xüsusiyyətləri bir-birindən asılıdır: birini gücləndirəndə digəri zəifləyə bilər. Kitabın nümunələri:

| Təsir | İzah | Praktiki nümunə |
| Simplicity → comprehensibility ↑ | Sadəlik başa düşülməni artırır | Az layer, aydın adlar: yeni developer tez başa düşür |
| Security ↔ usability | Təhlükəsizlik istifadə rahatlığını azalda bilər | Admin panel yalnız VPN daxilində açılır, evdən işləmək çətinləşir |
| Flexibility ↔ testability | Çevik (runtime-da konfiqurasiya olunan) sistem daha mürəkkəbdir, daha çox test tələb edir | Hər müştəri üçün fərqli workflow konfiqurasiyası: test kombinasiyaları partlayır |
| Adaptability/flexibility ↔ performance | Abstraksiya qatları və çeviklik adətən sürəti azaldır | Generic plugin sistemi vs birbaşa yazılmış sürətli kod |
| Performance ↔ timely completion | Yüksək performans tələbi layihəni gecikdirə bilər | Caching, optimizasiya, load test üçün əlavə həftələr |

Ona görə hər konkret sistem üçün keyfiyyət tələblərinin **prioritetlərini balanslaşdırmaq** lazımdır. Bütün keyfiyyətləri eyni anda maksimum etmək mümkün deyil. Bu, arxitektin əsas işidir.

!img assets/images/cpsa_f/05-03-quality-tradeoffs.webp | Şəkil 5.3. Keyfiyyət xüsusiyyətləri arasında trade-off-lar

## Tactics and practices (taktikalar və praktikalar)

Konkret keyfiyyət xüsusiyyətinə necə nail olmaq? **Universal resept yoxdur.** Arxitekt view-ları və texniki konsepsiyaları hazırlayarkən paralel olaraq, konkret vəziyyətə və kontekstə görə tədbirlər seçir. Aşağıdakılar tez-tez kömək edir, amma hər yerdə işləmir.

### Performance üçün taktikalar

- Load test aparmaq (ehtiyacı rəqəmlə görmək)
- Əlavə hardware (məsələn, daha çox yaddaş)
- Distribution-dan (paylanmadan) imtina etmək: şəbəkə çağırışları bahalıdır
- Redundancy (təkrarlanma) əlavə etmək, məsələn, cache və ya denormalizasiya edilmiş məlumat
- Komponentlər arasında kommunikasiyanı azaltmaq (chatty API əvəzinə batch)
- Sistemin çevikliyini azaltmaq

Siyahı mütləq deyil: bəzən **paylanma** performansı artırır (scale out), bəzən çeviklik (məsələn, runtime optimizer) performansı yaxşılaşdırır.

### Flexibility üçün taktikalar

Əvvəlcə soruş: sistemin **hansı hissəsi** çevik olmalıdır? Funksionallıq, data strukturu/modeli, xarici software, digər sistemlərə interfeyslər, UI, yoxsa hədəf platforma? Cavab çevikliyin əhatəsini daraldır. Sonra alternativ arxitekturaları scenario-larla yoxlayırsan.

- **Information hiding**: komponentin daxili detallarını gizlət, əlavə abstraksiya qatları qoy
- **Asılılıqları azalt**
- Dəyişiklikləri **lokal** saxla: dəyişiklik mümkün qədər az building block-a toxunsun
- Elementləri bir-birindən **decouple** et:
-- building block-lar həmişə **interfeys** vasitəsilə danışsın (C#-da `IPaymentGateway` kimi)
-- **adapter, facade, proxy** pattern-lərindən istifadə et
- Kodun **başa düşülənliyini** artır

### Traceability (izlənilə bilmə)

Keyfiyyət yönümlü inkişaf üçün vacib xüsusiyyətdir. Hər tələb **hər iki istiqamətdə** izlənə bilməlidir: mənbədən → təsvir → spesifikasiya → implementasiya → yoxlamaya (verification) qədər, və geriyə. Bunun üçün:

- Hər tələbin **unikal identifikatoru** olmalıdır (məs. REQ-112)
- Məlumatın necə, nə vaxt, kim tərəfindən və hansı alətlə toplanıb idarə olunacağı seçilməlidir

>> Praktiki nümunə
> Azure DevOps-da User Story #112 → commit mesajında "AB#112" → pull request → test case #430. Bu zəncir sənə həm "bu tələb harada implement olunub?", həm də "bu kod hansı tələbə görə yazılıb?" suallarına cavab verir.

## 5.2.2 Quantitative evaluation (kəmiyyətcə qiymətləndirmə)

Burada arxitekturanın artefaktları **rəqəmlə** ölçülür. Ardıcıl və uzun müddət ölçəndə **struktur dəyişikliklərinin trendini** görürsən (məsələn, asılılıqlar ay-ay artır).

Məhdudiyyətləri:

- Metrikalar sistemin **istismar (operability) və runtime keyfiyyəti** haqqında məlumat **vermir**.
- Nəticələri müqayisə etmək üçün **funksional və texniki kontekst** lazımdır: 2000 sətirlik sinif bir layihədə normal, digərində problem ola bilər.
- Amma kəmiyyət analizi sistemdə **kritik elementləri** (hotspot) tapmağa çox kömək edir.

Kəmiyyət metodlarının növləri:

| Növ | Nəyə baxır | Nümunə |
| Metrikalar | Asılılıqlar (incoming/outgoing), mürəkkəblik | Cyclomatic complexity, coupling |
| Prosesə yönəlik analiz | Dəyişikliklərin tezliyi | Git tarixçəsində ən çox dəyişən fayllar ("hotspot") |
| Arxitektura uyğunluğu (compliance) | Kod arxitektura qaydalarına əməl edirmi | "Domain layer Infrastructure-ə istinad etməməlidir" |
| Repository analizi | Kodun özü | Duplicate (təkrarlanan) kodun aşkarlanması |

### Architecture compliance (arxitekturaya uyğunluğun yoxlanması)

Arxitektura dizayn və implementasiyaya **məhdudiyyətlər** qoyur. Məsələn, layer-lər hansı sinfin hansını import edə biləcəyini müəyyən edir. Bu qaydalara **architecture standards** deyilir və kodun onlara uyğun olduğunu yoxlamaq lazımdır. Bu sadə iş deyil: layihədən və sistemin ölçüsündən asılı olaraq çox müxtəlif qaydalar ola bilər.

Bunun üçün alətlər var: əvvəlcədən qaydaları konfiqurasiya edirsən, alət kodu yoxlayır (Fəsil 6-da statik analiz alətləri).

>> .NET dünyasında
> **NetArchTest** və ya **ArchUnitNET** ilə unit test kimi arxitektura qaydası yazmaq olur (məs. "Domain assembly-si EF Core-dan asılı olmamalıdır"). **NDepend** asılılıq qrafikini, layer pozuntularını və metrikaları göstərir. Bunları CI pipeline-a qoşanda arxitektura "kağızda" qalmır.

### Metrics (metrikalar)

Layihə və kod üçün çoxlu metrika hesablamaq olar. Kitab onları sahələrə görə qruplaşdırır:

| Sahə | Metrika nümunələri |
| Requirements | Vaxt vahidində dəyişən tələblərin sayı |
| Source code | Coupling dərəcəsi, LOC (sətir sayı), şərh/kod nisbəti, static metodların sayı, cyclomatic complexity, sinifdə metod sayı, inheritance depth |
| Development process | Vaxt vahidində implement/test olunan feature-lar, yeni kod sətirləri, iclas vaxtının ümumi vaxta nisbəti, təxmin vs faktiki iş günləri, menecer/developer/tester nisbəti |
| Errors | Səhvin orta düzəlmə vaxtı, paket üzrə tapılan səhvlər |
| Testing | Test case sayı, sinif/paket üzrə test sayı, tələb üzrə test sayı (test coverage) |
| Design | Incoming/outgoing dependencies, instability, abstractness, distance |
| System | Resurs istifadəsi, konkret funksiya və ya use case-in icra vaxtı |

### Design metrikaları qısa izah

Kitab bu metrikaları yalnız sadalayır. Onlar Robert C. Martin-in paket metrikalarıdır və mənası belədir:

| Metrika | Mənası | Formula (məlumat üçün) |
| **Incoming dependencies** (Ca, afferent coupling) | Mənə neçə modul asılıdır | Sayılır |
| **Outgoing dependencies** (Ce, efferent coupling) | Mən neçə moduldan asılıyam | Sayılır |
| **Instability** (I) | Dəyişməyə nə qədər "meyllidir": 0 = stabil, 1 = qeyri-stabil | I = Ce / (Ca + Ce) |
| **Abstractness** (A) | Modulda abstrakt tiplərin (interface, abstract class) payı | A = abstrakt tiplər / bütün tiplər |
| **Distance** (D) | "İdeal xətt"dən uzaqlıq: stabil modul abstrakt, qeyri-stabil modul konkret olmalıdır | D = abs(A + I − 1) |

Məsələn, hamının istifadə etdiyi `Contracts` layihəsi (çox Ca, az Ce) stabildir, ona görə əsasən interfeyslərdən ibarət olmalıdır.

!img assets/images/cpsa_f/05-08-instability-abstractness.webp | Şəkil 5.4. Instability və abstractness: main sequence və ondan uzaqlıq (D)

### Cyclomatic complexity (McCabe metrikası)

**Thomas J. McCabe** 1976-cı ildə təqdim edib. Kodda **xətti müstəqil yolların sayını** göstərir. Hesablama control flow graph üzərindən:

> **M = e − n + 2p**
> e = qrafın kənarlarının (edges) sayı, n = düyünlərin (nodes) sayı, p = ayrı control flow qraflarının sayı (hər funksiya/metod üçün bir qraf).

Praktikada sadə qayda: bir metod üçün **M = qərar nöqtələrinin sayı + 1** (hər `if`, `while`, `for`, `case`, `&&`, `||`, `?:` bir qərar nöqtəsidir).

>> C# nümunəsi
> Metodda bir `if` və bir `foreach` var, başqa budaqlanma yoxdur: M = 2 + 1 = **3**. Yəni bütün kənarları əhatə etmək üçün ən çox 3 test case lazımdır.

McCabe dəyəri nə deyir:

- Modulun keçə biləcəyi yolların sayı üçün **aşağı həddir** (lower bound)
- Control flow qrafının bütün kənarlarını (branch coverage) əhatə etmək üçün lazım olan test case sayı üçün **yuxarı həddir** (upper bound)
- **Aşağı** M: modul asan başa düşülür, test olunur, saxlanılır. **Yüksək** M: mürəkkəb və çətin test olunan modul
- İstisna: mürəkkəbliyi azaltmaq çətindirsə və ya modul yüksək M-ə baxmayaraq aydındırsa (məs. böyük, amma sadə `switch`), xəbərdarlığı söndürmək (suppress) olar

### Goodhart's Law (Qudhart qanunu)

Metrika problemə **işarə** edə bilər, amma müəyyən rəqəm hökmən problem olduğunu **göstərmir**. Metrikalarla ehtiyatlı olmaq lazımdır.

Kitabın nümunəsi ("cobra effect" kimi tanınan hekayə): Hindistanda Britaniya hökuməti zəhərli ilanlarla mübarizə üçün hər ölü ilana mükafat təyin etdi. İnsanlar ilan ovlamaq əvəzinə ilan **yetişdirməyə** başladılar. Mükafat ləğv olunanda ilanları buraxdılar və problem əvvəlkindən də pisləşdi.

>> Goodhart's Law
> "When a measure becomes a target, it ceases to be a good measure." Yəni ölçü **hədəfə** çevriləndə yaxşı ölçü olmaqdan çıxır.
> Proqramda: "test coverage 90% olmalıdır" hədəfi qoyulanda assert-siz, heç nəyi yoxlamayan testlər yazılır. "Gündə X sətir kod" hədəfi şişirdilmiş koda gətirir. Metrikanı **trend və siqnal** kimi istifadə et, KPI kimi yox.

## 5.3 Side Note: Prototype və technical proof of concept

>> Side Note
> Bu bölmə kitabda "Side Note" kimi qeyd olunub, yəni hazırkı Foundation kurrikulumunun əsas hissəsi deyil. Qısa bil, kifayətdir.

Niyə lazımdır? Stakeholder-lər tələbləri tam və aydın ifadə etməkdə çətinlik çəkir, istifadəçi ilə developer arasında əməkdaşlıq çox vaxt analiz mərhələsindən sonra kəsilir. Bəzi tələbləri (məsələn, real-time tələblər) yalnız kağız üzərində təsvirlə təmin etmək olmur. Ona görə bəzi aspektləri əvvəlcədən **sınaq sistemində** yoxlamaq lazım ola bilər.

| | Technical proof of concept (PoC) | Prototype |
| Məqsəd | Texniki komponentlərin bir-biri ilə **düzgün işləyib-işləmədiyini** yoxlamaq | Planlaşdırılan məhsulun **sadələşdirilmiş eksperimental modeli** |
| Real funksionallıq | Rol oynamır | Məqsədi üçün lazım olan funksiyaları ehtiva edir |
| Nümunə | "SignalR + Azure Service Bus + Redis backplane birlikdə 5000 bağlantını saxlayırmı?" | Müştəriyə göstərmək üçün sifariş ekranlarının işləyən maketi |

### Prototipin faydaları və çatışmazlıqları

| Faydalar | Çatışmazlıqlar |
| Tələbləri və texniki problemləri əyani göstərir | Əlavə inkişaf əməyi (prototip + əsl məhsul) |
| İstifadəçilər erkən təcrübə qazanır, müzakirə və qərar üçün baza yaranır | "Atılacaq" prototip atılmır və zəif həll kimi məhsulda qalır |
| Sürətli nəticə, həllin yararlılığı haqqında erkən rəy → risk azalır | Prototip keyfiyyətli sənədləşmənin "əvəzi" kimi görülə bilər |
| QA komandası prosesə əvvəldən qoşulur | |

Alətlərlə sürətləndirilmiş prototipləməyə **rapid prototyping** deyilir.

### Prototip növləri

| Növ | Məqsəd | Sonra nə olur |
| **Demonstration prototype** | Sifariş qazanmaq üçün; maraqlı tərəflərə məhsulun necə görünəcəyini göstərir | **Mütləq atılmalıdır** |
| **"Real" prototype** | Tətbiq sahəsinin modelləşdirilməsi ilə paralel; UI və ya funksional elementləri göstərir | Analiz üçün istifadə olunur |
| **Laboratory sample** | Eksperimental; dizayn sualları və alternativlərə cavab tapmaq | Sualı cavablandırır |
| **Pilot system** | Evolutionary prototyping zamanı məhsulun nüvəsi; istifadəçilərlə dövrlərlə inkişaf edir | Məhsula çevrilir, ona görə **çox diqqətli dizayn** tələb edir |

## 5.4 Architecture analysis (arxitektura analizi)

Review, unit/acceptance/regression testlərlə yanaşı, arxitektura analizi arxitektin gündəlik işində vacib texnikadır. Uyğun keyfiyyət modeli və funksional proseslərin təyini ilə yanaşı, ən vacib ön şərt **tələblərin və arxitektura məqsədlərinin analizidir**.

Nəticələr robustness, availability, security kimi **keyfiyyət meyarlarına** görə qiymətləndirilir. Bu meyarlar tələblərin spesifikasiyası mərhələsində **erkən təyin edilməli və prioritetləşdirilməlidir**.

## 5.4.1 ATAM (Architecture Tradeoff Analysis Method)

>> Status qeydi
> Kitabda ATAM bölməsi "Side Note" kimi işarələnib, amma LG 4-3 ATAM-ı keyfiyyət analizi metoduna nümunə kimi adını çəkir. Bundan əlavə, ATAM-ın içindəki **quality tree** və **quality scenario** imtahanın əsas mövzularıdır (LG 4-2). Ona görə bu bölməni diqqətlə oxu.

**ATAM** keyfiyyətcə arxitektura qiymətləndirməsi üçün metodik yanaşmadır və planlaşdırılan sistem üçün uyğun arxitekturanı seçməyə kömək edir. **Carnegie Mellon Universitetinin Software Engineering Institute (SEI)** tərəfindən hazırlanıb və bu sahədə aparıcı metoddur.

| ATAM-ın faydaları | ATAM üçün ön şərtlər |
| Keyfiyyət tələbləri açıq (explicit) olur | Sistem arxitektoru (və ya texniki əlaqə şəxsi) |
| Arxitektura sənədləşməsi yaxşılaşır | Arxitektura sənədləri |
| Arxitektura qərarları üçün sənədləşmiş əsas yaranır | Müştəri tərəfdən məsul funksional əlaqə şəxsi |
| Risklər erkən aşkarlanır | |
| İştirakçılar arasında ünsiyyət yaxşılaşır | |

### Qiymətləndirmə prosesi: 4 faza

| Faza | Nə baş verir |
| **1. Preparation** (hazırlıq) | Müştəri/sifarişçi prosesə qatılacaq **stakeholder-ləri müəyyən edir**. Adətən kiçik komanda: ən azı (müştəri) rəhbərliyi və layihə rəhbərliyi |
| **2. Kickoff phase** (başlanğıc) | Qiymətləndirmə **metodu təqdim olunur** (məqsəd: risk və non-risk tapmaq, tədbirləri təsvir etmək). Müştəri **biznes məqsədlərini** təqdim edir. Arxitekt **arxitekturanı** təqdim edir: tam kontekst (qonşu sistemlər daxil), top-level building block-lar, ən vacib use case və ya change scenario-ların runtime view-ları |
| **3. Evaluation phase** (qiymətləndirmə) | Stakeholder-lər vacib keyfiyyət tələblərini **quality tree**-də toplayır, ən vacib keyfiyyət məqsədləri üçün **scenario** yazır. Sonra arxitektura yanaşmaları və scenario-lar **analiz olunur** |
| **4. Conclusion** (yekun) | **Nəticələr təqdim olunur** |

!img assets/images/cpsa_f/05-06-atam.webp | Şəkil 5.5. ATAM: fazalar, girişlər və nəticələr

### ATAM-ın nəticələri: 4 kateqoriya (+ risk themes)

Scenario-lar analiz edildikdən sonra qərarlar dörd kateqoriyaya bölünür. Bu terminlər imtahanda tez-tez soruşulur:

| Termin | Mənası | Web mağaza nümunəsi |
| **Risk** | Vəziyyətin inkişafından asılı olaraq biznes məqsədlərinin ödənməsini təhlükəyə ata bilən arxitektura elementi/qərarı | Bütün sifarişlər tək SQL Server instance-ında, failover yoxdur |
| **Non-risk** | Hər halda (risksiz) ödənən scenario; yaxşı qərar | Statik fayllar CDN-dən verilir, yük artımı problem deyil |
| **Sensitivity point** | Kiçik dəyişikliyin belə geniş nəticə verdiyi yer; bir keyfiyyət meyarı üçün kritik komponent | Cache TTL dəyəri: 5 dəq-dən 5 san-yə endirəndə DB yükü kəskin artır (performance) |
| **Trade-off point** (compromise) | Bir dizayn qərarının **bir neçə** keyfiyyət xüsusiyyətinə qarşılıqlı təsir etdiyi yer | Bütün API çağırışlarının şifrələnməsi: security artır, latency artır |

Risklər sonra **risk themes** (risk mövzuları) şəklində qruplaşdırılır: oxşar risklər birləşdirilir və onların **biznes məqsədlərinə necə təhlükə yaratdığı** göstərilir.

>> Sensitivity point vs trade-off point
> **Sensitivity point** = bir keyfiyyət xüsusiyyəti bu yerə çox həssasdır. **Trade-off point** = bu yer **bir neçə** keyfiyyət xüsusiyyəti üçün sensitivity point-dir və onlar əks istiqamətə çəkir. Hər trade-off point həm də sensitivity point-dir, əksi doğru deyil.

Kitabdakı ATAM sxemi (Fig. 5–3) axını belə göstərir: **business drivers** → **quality attributes** → **scenarios**; **architectural plan** → **architectural approaches** → **architectural decisions**. Analiz bunları birləşdirir və nəticədə trade-off-lar, sensitivity point-lər, non-risk-lər və risk-lər çıxır; risklər **risk themes**-ə "distillə" olunur və onların biznes məqsədlərinə təsiri göstərilir.

!img assets/images/cpsa_f/05-07-risk-sensitivity-tradeoff.webp | Şəkil 5.6. Risk, non-risk, sensitivity point və trade-off point. Trade-off-da hər iki göstərici (security və latency) artır

### Quality tree (keyfiyyət ağacı)

**Quality tree** sistemin keyfiyyət tələblərini **iyerarxik şəkildə** dəqiqləşdirir. ATAM ədəbiyyatında buna **utility tree** də deyilir.

- **Kök/yuxarı**: ümumi keyfiyyət ("specific quality")
- **Budaqlar**: əsas meyarlar (efficiency, maintainability, availability ...)
- **Alt budaqlar**: daha konkret meyarlar (latency, throughput ...)
- **Yarpaqlar (leaves)**: **scenario-lar**, yəni xüsusiyyəti mümkün qədər konkret və detallı təsvir edən cümlələr

Kitabdakı nümunənin strukturu (öz sözlərimlə):

| Səviyyə 1 | Səviyyə 2 | Yarpaq: scenario nümunəsi |
| Efficiency | Latency, Throughput | 1000-dən çox paralel istifadəçi, cavab 1 saniyədən az |
| Maintainability | New middleware, New product category | Yeni məhsul kateqoriyasının realizasiyası 30 adam-gündən az |
| Availability | Hardware failure, Operational failure | (hər biri üçün ayrıca scenario) |

**Prioritetləşdirmə:** scenario-lar iki baxımdan prioritet alır:

- **Aparıcı stakeholder-lər**: biznes faydasına görə
- **Arxitektlər**: texniki mürəkkəbliyinə (çətinliyinə) görə

Klassik ATAM-da hər yarpağa (High/Medium/Low) cütü verilir, məsələn (H, H) = biznes üçün çox vacib və texniki cəhətdən çətin. Belə scenario-lar qiymətləndirmədə **ilk** yoxlanılır. Kitabın şəklində prioritet rəqəmlə göstərilib (1, 2, 3); prinsip eynidir.

!img assets/images/cpsa_f/05-04-quality-tree.webp | Şəkil 5.7. Quality tree: budaqlar, yarpaqlarda scenario-lar və (biznes, texniki) prioritetləri

### Qiymətləndirmə zamanı verilən suallar

Qiymətləndirmə adətən kiçik qrupda, arxitektlə birlikdə, **prioritet sırasına görə** keçirilir (dəqiq desək, hər scenario-nun ödənməsi ilə bağlı **risklər** qiymətləndirilir). Hər scenario üçün:

- Bu scenario-ya nail olmaq üçün hansı arxitektura qərarları verilib?
- Hansı arxitektura yanaşması (approach) onu dəstəkləyir?
- Hansı kompromislərə razılaşılıb?
- Başqa keyfiyyət xüsusiyyətlərinə və ya arxitektura məqsədlərinə təsir varmı?
- Hansı risklər var?
- Bu qərarı hansı analiz, prototip və ya ekspert rəyi dəstəkləyir?

Sonda əlində olmalıdır:

- Müəyyən edilmiş scenario-lar və arxitektura məqsədləri baxımından **arxitekturanın keyfiyyəti** haqqında təsəvvür
- Ən vacib scenario-ların həyata keçirilməsi ilə bağlı **risklər**
- Riskləri aradan qaldırmaq üçün **mümkün tədbirlər**
- **Risksiz** nail olunan scenario-lar

## Quality scenarios (keyfiyyət ssenariləri)

ATAM-da keyfiyyət xüsusiyyətləri **scenario**-larla təsvir olunur (scenario-based architecture evaluation). Scenario:

- sistemin konkret vəziyyətdə **necə reaksiya verdiyini** təsvir edir,
- stakeholder-lərin sistemlə qarşılıqlı əlaqəsini göstərir,
- keyfiyyət xüsusiyyətinə nail olmağın risklərini qiymətləndirməyə imkan verir,
- ən vacibi: hamının "reliability" və ya "performance" sözündən **eyni şeyi** başa düşməsini təmin edir.

"Sistem sürətli olmalıdır" keyfiyyət tələbi deyil. "Normal yükdə məhsul axtarışının nəticəsi 95% hallarda 1 saniyədən tez göstərilir" isə yoxlanıla bilən scenario-dur.

### Scenario növləri

| Növ | Nəyi təsvir edir | Nümunə |
| **Application scenarios** (usage, tətbiq) | Runtime-da konkret stimula reaksiya; performance/efficiency da buraya daxildir | Normal iş rejimində qiymət sorğusunun cavabı 5 saniyədən tez göstərilir |
| **Change scenarios** (dəyişiklik) | Sistemə və ya onun ətrafına dəyişiklik ediləndə nə olur | Yeni brauzer versiyasının dəstəyi 30 adam-gündən az vaxtda proqramlaşdırılıb test olunur |
| **Stress / limit scenarios** (stress, sərhəd) | Ekstremal vəziyyətlərə reaksiya | Normal iş zamanı CPU sıradan çıxanda ehtiyat sistem 15 dəqiqə ərzində işə düşür |

### Scenario-nun 6 elementi

Kitab Bass, Clements, Kazman-ın siyahısına əsaslanır:

| Element | Mənası | Nümunə (web mağaza) |
| **Source** (trigger source, mənbə) | Stimul haradan/kimdən gəlir | Xarici sistem: ödəniş provayderi |
| **Trigger / stimulus** (tətik) | Konkret hadisə: istifadəçi funksiyanı çağırır, komponent sıradan çıxır və s. | Gözlənilməz formatda callback mesajı göndərir |
| **Environment** (mühit) | Tətik baş verən anda sistemin vəziyyəti | Normal iş rejimi (və ya yüksək yük, overload) |
| **System artifact** (artefakt) | Tətikdən təsirlənən hissə | Payment komponenti / bütün sistem |
| **Response** (cavab) | Sistemin reaksiyası | Mesaj rədd edilir və loglanır, operator xəbərdar edilir, sifariş qəbulu davam edir |
| **Response measure** (cavab ölçüsü) | Cavabın keyfiyyətini ölçmək/qiymətləndirmək üçün meyar | Heç bir downtime yoxdur; operator 1 dəqiqə ərzində xəbərdar edilir |

>> Yadda saxlamaq üçün
> Bir cümlədə: **[Source]** **[Environment]** vəziyyətində **[Artifact]**-a **[Stimulus]** göndərir, sistem **[Response]** edir və bu **[Response measure]** ilə ölçülür.
> Kitab "trigger" sözünü işlədir, digər mənbələr (və imtahan sualları) çox vaxt "**stimulus**" deyir: ikisi eyni şeydir.

!img assets/images/cpsa_f/05-05-scenario-elements.webp | Şəkil 5.8. Keyfiyyət scenario-sunun 6 elementi

### Performance və reliability scenario-larının tipik elementləri

Kitab (Tab. 5–2, 5–3) iki keyfiyyət xüsusiyyəti üçün hər elementin tipik dəyərlərini verir. Qısa xülasə:

| Element | Performance scenario | Reliability scenario |
| Source | Daxili və ya xarici | Daxili və ya xarici |
| Trigger | İstənilən hadisə: periodik, sporadik, təsadüfi | Xəta, komponentin sıradan çıxması/itməsi, servisin düzgün və ya səhv istifadəsi |
| Environment | Normal iş, yüksək yük, overload | Normal iş və ya zəifləmiş (degraded) rejim |
| Artifact | Bütün sistem | Bütün sistem və ya istənilən komponent |
| Response | Sistem tam, yoxsa qismən işləyir; cavab vaxtı və resurs istifadəsinə təsir | Xətanı aşkarlayıb düzəldir, məsulu xəbərdar edir, nasaz komponenti söndürür/əvəz edir; və ya xəta vəziyyətinə keçir |
| Response measure | Latency, reaction time, throughput; error rate, itirilən məlumat, əlçatanlıq dalğalanmaları | Availability/bərpa vaxtları, xətanın aşkarlanmasından düzəlməsinə qədər vaxt, degraded rejimdə qala biləcəyi müddət |

## 5.5 Özünü yoxla

Kitabın 5.5 bölməsi LG 4-1 … LG 4-4 üzrə kurrikulumdan çıxarışlar verir. Öz sözlərimlə, bu fəsli bitirdikdən sonra bunları bacarmalısan:

- "Quality" və "quality characteristic" anlayışlarını ISO 25010 əsasında izah etmək, xüsusiyyətlər arasındakı **asılılıq və ziddiyyətləri** göstərmək
- Keyfiyyət tələbi yazmaq, **scenario** və **quality tree** qurmaq
- ATAM kimi metodla kiçik sistemi **keyfiyyətcə** analiz etmək, məlumat mənbələrini bilmək
- **Kəmiyyət** analizi yanaşmalarını bilmək: LOC, cyclomatic complexity və digər metrikalar kritik hissələri tapmağa kömək edir
- Metrikanı hədəf etməyin onu dəyərsizləşdirdiyini başa düşmək (**Goodhart's Law**)

>> Məşq (öz layihən üzərində)
> Öz layihən üçün 3 keyfiyyət məqsədi seç (məs. performance, security, maintainability). Hər biri üçün 6 elementli bir scenario yaz və kiçik quality tree çək. Sonra hər scenario-ya (biznes faydası, texniki çətinlik) prioriteti ver. Bu, imtahandakı scenario suallarını avtomatik tanımağa kömək edir.


## Fəsil 5 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| architecture analysis | arxitektura analizi | Arxitekturanın tələblərə uyğunluğunu qiymətləndirmək, risk tapmaq |
| quality model | keyfiyyət modeli | Keyfiyyəti ölçülə bilən xüsusiyyətlərə bölən model (məs. ISO 25010) |
| quality characteristic | keyfiyyət xüsusiyyəti | Reliability, security, maintainability və s. |
| ISO/IEC 25010 (SQuaRE) | ISO keyfiyyət standartı | 8 əsas xüsusiyyət; ISO 9126-nın yerini alıb |
| sub-characteristic | alt xüsusiyyət | Məs. availability → reliability-nin altında |
| quality requirement | keyfiyyət tələbi | Sistemin **necə** işləməli olduğu (qeyri-funksional) |
| scalability (vertical / horizontal) | miqyaslana bilmə (şaquli / üfüqi) | Daha güclü server vs daha çox server |
| trade-off | kompromis | Bir keyfiyyəti artırmaq digərini azaldır |
| tactic | taktika | Konkret keyfiyyətə nail olmaq üçün tədbir |
| information hiding | məlumatın gizlədilməsi | Daxili detalları interfeys arxasında saxlamaq |
| traceability | izlənilə bilmə | Tələbdən koda və testə qədər iki istiqamətli əlaqə |
| qualitative evaluation | keyfiyyətcə qiymətləndirmə | Scenario, quality tree, ATAM ilə |
| quantitative evaluation | kəmiyyətcə qiymətləndirmə | Metrikalarla, rəqəmlə |
| architecture compliance | arxitekturaya uyğunluq | Kodun arxitektura qaydalarına əməl etməsi |
| metric | metrika | Ölçülə bilən göstərici (LOC, coupling ...) |
| cyclomatic complexity (McCabe) | siklomatik mürəkkəblik | Müstəqil yolların sayı, M = e − n + 2p |
| instability / abstractness / distance | qeyri-stabillik / abstraktlıq / məsafə | Paket səviyyəli design metrikaları |
| Goodhart's Law | Qudhart qanunu | Ölçü hədəfə çevriləndə yaxşı ölçü olmur |
| technical proof of concept | texniki konsept sübutu | Texniki komponentlərin birgə işləməsini yoxlamaq |
| prototype | prototip | Məhsulun sadələşdirilmiş eksperimental modeli |
| ATAM | Arxitektura kompromis analizi metodu | SEI-nin scenario əsaslı qiymətləndirmə metodu |
| quality tree / utility tree | keyfiyyət ağacı | Keyfiyyət tələblərinin iyerarxiyası, yarpaqları scenario-dur |
| quality scenario | keyfiyyət ssenarisi | Source, stimulus, environment, artifact, response, response measure |
| risk / non-risk | risk / risk olmayan | Biznes məqsədini təhlükəyə atan / təhlükəsiz qərar |
| sensitivity point | həssaslıq nöqtəsi | Kiçik dəyişikliyin bir keyfiyyətə böyük təsiri |
| trade-off point | kompromis nöqtəsi | Bir qərarın bir neçə keyfiyyətə əks təsiri |
| risk theme | risk mövzusu | Oxşar risklərin qrupu və biznesə təsiri |

## İmtahan üçün vacib

>> Fəsil 5: təkrar üçün qısa siyahı
> - Qiymətləndirmə iki növdür: **qualitative** (scenario, quality tree, ATAM) və **quantitative** (metrikalar). Metrikalar runtime/istismar keyfiyyətini göstərmir.
> - **ISO/IEC 25010** 8 əsas xüsusiyyət: functional suitability, reliability, usability, performance efficiency, security, compatibility, maintainability, portability. 9126-ya **security** və **compatibility** əlavə olunub.
> - **Availability** reliability-nin, **testability** və **modularity** maintainability-nin, **interoperability** compatibility-nin alt xüsusiyyətidir.
> - Keyfiyyət xüsusiyyətləri **açıq yazılmalıdır**; "özlüyündə aydın" saymaq olmaz. Arxitekt onları özü tələb etməlidir.
> - Keyfiyyətlər bir-birinə təsir edir: security ↔ usability, flexibility ↔ testability, flexibility ↔ performance, performance ↔ vaxtında bitirmə. Prioritetləri **balanslaşdırmaq** lazımdır.
> - Universal taktika yoxdur; flexibility üçün: information hiding, az asılılıq, lokal dəyişikliklər, interfeyslər, adapter/facade/proxy.
> - **Scalability**: vertical (daha güclü maşın) vs horizontal (daha çox maşın).
> - **Traceability**: tələbdən verification-a qədər iki istiqamətdə; unikal ID tələb edir.
> - Scenario-nun 6 elementi: **source, stimulus (trigger), environment, artifact, response, response measure**.
> - Scenario növləri: **application (usage)**, **change**, **stress/limit**.
> - **Quality tree**: yuxarıda ümumi keyfiyyət, aşağıda konkret meyarlar, **yarpaqlar = scenario-lar**. Prioritet: biznes faydası (stakeholder) + texniki çətinlik (arxitekt).
> - **ATAM** (SEI): 4 faza: preparation, kickoff, evaluation, conclusion. Nəticələr: **risks, non-risks, sensitivity points, trade-off points**, risklər **risk themes**-ə qruplaşır.
> - Trade-off point = bir neçə keyfiyyət üçün sensitivity point.
> - **Cyclomatic complexity** (McCabe, 1976): M = e − n + 2p; test case sayı üçün yuxarı hədd, yollar üçün aşağı hədd. Yüksək M həmişə problem demək deyil.
> - **Goodhart's Law**: ölçü hədəfə çevriləndə yaxşı ölçü olmaqdan çıxır.
> - Prototype vs PoC: PoC texniki birgə işləməni yoxlayır, real funksionallıq rol oynamır. Demonstration prototype mütləq atılır, pilot system məhsula çevrilir (Side Note).
