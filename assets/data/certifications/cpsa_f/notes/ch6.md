# Fəsil 6: Arxitekt üçün alətlər (Side Note: Tools)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> İmtahan materialı deyil
> Bu fəsil kitabda "Side Note" kimi verilib və hazırkı CPSA-F kurrikulumunda yoxdur. İmtahanda konkret alət adları soruşulmur. Bu qeydlər yalnız ümumi təsəvvür üçündür: oxu, alət kateqoriyalarını tanı və keç.

## 6.1 Alət seçəndə ümumi meyarlar

Hər alət öz işini tam və etibarlı görməli, digər sahələrə minimum təsir etməlidir. Kitab bundan əlavə iki ümumi məsələni vurğulayır:

- **Xərclər (costs)**: ödəniş modeli müxtəlif olur (birdəfəlik lisenziya, sistem ölçüsünə görə qiymət, lisenziya + illik maintenance, lizinq və s.). Yalnız lisenziya qiymətinə baxma: **administrasiya, istismar və öyrənmə/təlim xərcləri** çox vaxt lisenziyadan baha olur.
- **Lisenziya şərtləri (licensing)**: xüsusən freeware və open-source üçün vacibdir. Üç tipik variant:
-- istənilən məqsədlə pulsuz istifadə (məs. MIT, Apache 2.0 kimi icazəli lisenziyalar)
-- yalnız qeyri-kommersiya istifadəsi pulsuzdur
-- alətlə yaradılan sistemin də **eyni lisenziya** ilə yayılmasını tələb edən lisenziyalar (copyleft, məs. GPL): məhsulu satmaq əvəzinə kodu açmaq məcburiyyəti yarana bilər

Lisenziya pozuntusu məhkəmə iddiası və böyük xərc deməkdir. Şübhə olanda alət, framework və ya library istifadə etməzdən **əvvəl** hüquqi məsləhət al. NuGet paketi əlavə edəndə də lisenziyasına baxmaq vərdiş olmalıdır.

## Alət kateqoriyaları: ümumi baxış

| Kateqoriya | Nə üçündür | Kitabdakı nümunələr | .NET/Microsoft dünyasında |
| **Requirements management** | Tələbləri toplamaq, idarə etmək, arxitektura ilə izlənilə bilməni (traceability) təmin etmək | Rational DOORS, Polarion, Enterprise Architect, CaliberRM | Azure DevOps Boards, Jira |
| **Modeling** | Funksional və texniki modelləri (UML, SysML, ER, BPMN, state chart) qurmaq | Enterprise Architect, Visual Paradigm, StarUML, ArgoUML, Rational Software Architect | Enterprise Architect, draw.io, PlantUML, Structurizr (C4) |
| **Static code analysis** | Kodu işə salmadan yoxlamaq: mürəkkəblik, asılılıqlar, arxitektura qaydalarına uyğunluq | SonarQube, Sonargraph, Sotograph, structure101, Coverity, JDepend, FindBugs | SonarQube, NDepend, Roslyn analyzers, NetArchTest/ArchUnitNET |
| **Dynamic analysis** | Runtime davranışı: sürət, yaddaş, komponentlərin istifadə tezliyi | AppDynamics, JProfiler, Perf4J | dotTrace, dotMemory, Visual Studio Profiler, Application Insights |
| **Configuration and version management** | Versiyalar, branch-lar, konfiqurasiyanın bərpası və inventarı | Git, Subversion, Mercurial, Maven/Nexus, Team Foundation Server | Git, Azure Repos, NuGet feed (Azure Artifacts) |
| **Code management** | Kod yazmaq, refactoring, debugging, IDE | Eclipse, IntelliJ, NetBeans, Visual Studio, Xcode | Visual Studio, Rider, VS Code, ReSharper |
| **Testing** | Unit, integration, load, acceptance, resilience testləri | xUnit ailəsi, Cucumber, JMeter, Chaos Monkey, Gauge | xUnit/NUnit/MSTest, SpecFlow/Reqnroll, k6/JMeter, Moq |
| **Documentation** | Qərarları, strukturları, konsepsiyaları uzunmüddətli ötürmək | Office, Markdown/DocBook, wiki-lər (Confluence, MediaWiki), modeling alətlərinin generatorları | Confluence, Azure DevOps Wiki, Markdown + docs-as-code, arc42 şablonu |

!img assets/images/cpsa_f/06-01-tool-categories.webp | Şəkil 6.1. Arxitektin alət kateqoriyaları

## 6.2–6.9 Hər kateqoriya qısaca

### Requirements management (6.2)

Məqsəd: sifarişçi ilə podratçının sistemi **eyni cür başa düşməsi**. Nəticə sənəd çox vaxt müqavilənin əsası olur, ona görə strukturlu olmalıdır.

- Seçim meyarları: sənədləşmə və analiz dəstəyi, mətn və qrafik təqdimat, redundancy-nin azaldılması, **tələb ↔ arxitektura izlənilə bilməsi**, komanda işi, versiya idarəsi
- Çətinlik: qrafik modelləri (UML, mind map) çox vaxt bir neçə nəfər eyni anda redaktə edə bilmir, birləşdirmək (merge) çətin və səhvə meyllidir

### Modeling tools (6.3)

- Meyarlar: standart notasiyalar (UML, SysML, BPMN, ER), qeyri-formal modellər, müxtəlif view-lar, statik və dinamik modelləşdirmə, model yoxlaması, diaqram və obyektlərin ayrılması (obyekti bir neçə diaqramda təkrar istifadə), meta-model və öz DSL-ini təyin etmək, Git ilə inteqrasiya, çox istifadəçili iş, sənəd generasiyası, **koddan reverse engineering**
- Çətinliklər: eyni anda redaktə və merge problemi; notasiya texniki olmayan stakeholder-lər üçün çətindir; IDE ilə zəif inteqrasiya olanda developer-lər aləti qəbul etmir

### Static code analysis (6.4)

Kodu işə salmadan formal yoxlamalar aparır. Mürəkkəbliyi ölçür, asılılıqları göstərir və **implementasiyanın arxitektura qaydalarına (icazəli asılılıqlara) uyğun olub-olmadığını** yoxlayır. Fəsil 5-dəki architecture compliance və metrikalar bu alətlərlə edilir.

- Meyarlar: **build prosesinə inteqrasiya** (CI), müxtəlif formatda hesabat və vizuallaşdırma, çevik qaydalar və metrikalar, bir neçə dil dəstəyi, hansı kodun yoxlanacağını seçmək
- Çətinlik: birbaşa asılılıqları (çağırış, using) tapmaq asandır, **dolayı asılılıqları** (dependency injection, data strukturları, runtime vasitəsilə) analiz etmək xeyli çətindir. .NET-də DI konteynerdə qeydiyyat buna yaxşı nümunədir

### Dynamic analysis (6.5)

Proqram **işləyərkən** davranışını ölçür: sürət, komponentlərin nisbi vaxtı, yaddaş istifadəsi, istifadə statistikası.

- Meyarlar: ölçmənin runtime, yaddaş və CPU-ya **minimum təsiri**, nəticələrin hədəf auditoriyaya uyğun təqdimatı, paylanmış sistemlərə uyğunluq
- Çətinliklər: **ölçmənin özü sistemə təsir edir** (fizikadakı Heisenberg prinsipinə bənzər), xüsusən paralel proseslərdə; toplanan məlumatın həcmi tez anlaşılmaz olur

### Configuration and version management (6.6)

Konfiqurasiya elementlərini təyin etmək və seçmək, inventar aparmaq, keçmiş konfiqurasiyanı bərpa etmək.

- Meyarlar: böyük komandalar üçün miqyaslanma, branch/versiya variantları, etibarlılıq, digər alətlərlə inteqrasiya (issue tracker, build)
- Çətinliklər: terminlər alətdən asılıdır; böyük sistemdə branching/merging hələ də səhvə meyllidir, **diaqram, model və binary faylları merge etmək praktiki olaraq mümkün deyil**; dev → test → prod mühitləri arasında keçid və hüquq strategiyaları üçün standart həll yoxdur

### Code management (6.7)

Syntax-based editorlar, **refactoring** alətləri (davranışı dəyişmədən strukturu dəyişmək), debugger-lər və IDE-lər. Çətinliklər: böyük kod bazasında stabillik, qarışıq dillər, build/deploy və test alətləri ilə inteqrasiya.

### Testing tools (6.8)

Avtomatik unit və integration testlər arxitektə building block-ların strukturu və daxili interfeysləri haqqında **erkən rəy** verir. Testlər çox vaxt yeni building block-un **ilk istifadəçisidir**. Növlər: unit, runtime (load, stress, robustness), penetration testlər, test case və test data idarəsi.

- Meyarlar: IDE inteqrasiyası, testlərin sadə və icra oluna bilən təsviri, hesabat, bir neçə icradan **trend** çıxarmaq
- Çətinliklər: paylanmış sistemlər, test case və test data-nın sinxron versiyalanması, UI testlərinin avtomatlaşdırılması, hələ mövcud olmayan xarici sistemlərin **mock** edilməsi

### Documentation tools (6.9)

Qərarları, strukturları və konsepsiyaları uzun müddət ötürmək üçün mətn və qrafik alətlər.

- Meyarlar: komandaya uyğunluq, versiyaların müqayisəsi, versiya idarəsi ilə inteqrasiya, korporativ standartlara uyğunluq, **stakeholder-ə xüsusi sənəd** generasiyası, software release-ləri ilə sinxronlaşma, issue tracker inteqrasiyası
- Çətinliklər: versiya idarəsi, eyni anda redaktə və konfliktlər (Word kimi alətlərdə diff/merge çətindir), müxtəlif auditoriya üçün çap və elektron formatlar, **redundancy-dən qaçmaq**: hər məlumat **bir yerdə** saxlanmalıdır ("single source" yanaşması)

>> Praktiki məsləhət
> Docs-as-code yanaşması (Markdown + PlantUML/Mermaid diaqramları + Git, arc42 şablonu ilə) bu çətinliklərin çoxunu həll edir: diff və merge işləyir, sənəd kodla eyni PR-da yenilənir, pipeline-da HTML/PDF generasiya olunur. Bu fikir Fəsil 4-dəki sənədləşmə prinsipləri ilə də uyğun gəlir.

## Fəsil 6 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| licensing conditions | lisenziya şərtləri | Aləti/kitabxananı kommersiya məhsulunda istifadə qaydaları |
| copyleft license | copyleft lisenziya | Törəmə məhsulun da eyni lisenziya ilə yayılmasını tələb edir |
| requirements management | tələblərin idarə edilməsi | Tələbləri toplamaq, versiyalamaq, izləmək |
| modeling tool | modelləşdirmə aləti | UML, BPMN və s. diaqramlar qurmaq |
| reverse engineering | əks mühəndislik | Mövcud koddan model/diaqram çıxarmaq |
| static code analysis | statik kod analizi | Kodu işə salmadan yoxlamaq |
| dynamic analysis / profiling | dinamik analiz / profilləmə | İşləyən proqramın davranışını ölçmək |
| configuration management | konfiqurasiya idarəsi | Versiyalar, branch-lar, konfiqurasiyanın bərpası |
| refactoring | refaktorinq | Davranışı dəyişmədən kodun strukturunu yaxşılaşdırmaq |
| mock | saxta obyekt (mock) | Testdə real xarici sistemin yerinə simulyasiya |

## İmtahan üçün vacib

>> Fəsil 6: təkrar üçün qısa siyahı
> - Bu fəsil **Side Note**-dur, hazırkı CPSA-F imtahanında yoxlanmır; konkret alət adlarını əzbərləməyə ehtiyac yoxdur.
> - Faydalı ümumi fikir: alət seçəndə lisenziya qiymətindən əlavə **təlim, administrasiya və istismar** xərclərini və **lisenziya şərtlərini** nəzərə al.
> - Fəsil 5 ilə əlaqə: architecture compliance yoxlaması və metrikalar **statik analiz alətləri** ilə avtomatlaşdırılır, amma alət arxitektin mühakiməsini əvəz etmir.
> - Alət kateqoriyalarını tanımaq kifayətdir: requirements, modeling, static analysis, dynamic analysis, version/configuration management, code management, testing, documentation.
