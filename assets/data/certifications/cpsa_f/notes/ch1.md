# Fəsil 1: Giriş (Introduction)
!sub "Software Architecture Fundamentals" kitabı üzrə Azərbaycanca izah qeydləri · CPSA-F hazırlığı · Bu, tərcümə deyil, öz sözlərimlə izahdır.

>> Bu qeydlərdən necə istifadə etməli
> Hər fəsli əvvəl bu qeydlərdən oxu, sonra kitabdakı ingiliscə mətnə qayıt. İmtahan ingiliscədir, ona görə vacib terminlər mötərizədə ingiliscə də yazılıb. Hər fəslin sonunda "İmtahan üçün vacib" siyahısı var: imtahandan əvvəl təkrar üçün ən qısa yol odur.

## Kitabın quruluşu (bütün fəsillər)

| Fəsil | Mövzu | İmtahan üçün? |
| 1. Introduction | Giriş, iSAQB, sertifikat səviyyələri | Ümumi məlumat, az sual |
| 2. Software Architecture Fundamentals | Əsas anlayışlar: arxitektura nədir, building block, interface, stakeholder, arxitektin rolu | Bəli, əsas fəsil |
| 3. Designing Software Architectures | Dizayn prosesi, prinsiplər (coupling, cohesion, SOLID), arxitektura nümunələri (patterns) | Bəli, ən böyük fəsil |
| 4. Description and Communication | View-lar (context, building block, runtime, deployment), UML, cross-cutting concepts, ADR, sənədləşmə qaydaları | Bəli |
| 5. Software Architectures and Quality | Keyfiyyət modelləri, quality scenarios, quality tree, ATAM, arxitekturanın qiymətləndirilməsi | Bəli |
| 6. Side Note: Tools | Arxitekt üçün alətlər (modeling, static analysis və s.) | Xeyr, əlavə məlumat |
| Appendices | Nümunə suallar, abbreviaturlar, glossary, ədəbiyyat | Glossary çox faydalıdır |

Kitabın özü deyir: imtahan üçün əsas olan **Fəsil 2–5**-dir. Kitabda "Side Note" yazılan bölmələr indiki Foundation kurrikulumundan çıxarılıb, imtahana hazırlaşanda onları ötürmək olar.

>> Bir vacib qeyd: kitab və kurrikulum versiyası
> Kitabın 2-ci nəşri 2023.1 kurrikulumuna əsaslanır. İmtahan isə hər zaman iSAQB-nin hazırkı kurrikulumuna görə olur. Mövzular əsasən eynidir, amma sual hazırlayanda rəsmi kurrikulumun öyrənmə məqsədlərinə (learning goals, LG) baxmaq lazımdır.

---

## 1.0 Niyə software arxitekturası vacibdir?

Bu gün proqram təminatı hər yerdədir: təyyarələr, bank köçürmələri, telefon zəngləri, paltaryuyan maşın, avtomobil. Proqram adətən tək işləmir, hardware ilə birlikdə və ya şirkətin biznes proseslərinin içində işləyir. Şirkətlərin dəyəri və uğuru getdikcə daha çox proqramın keyfiyyətindən asılı olur.

Proqram mühəndislərinin qarşısındakı problem budur: getdikcə **daha mürəkkəb tələbləri**, **daha sürətli**, **daha az büdcə ilə**, amma **yüksək keyfiyyətlə** həyata keçirmək. Proqram sistemləri insanın yaratdığı ən mürəkkəb sistemlərdəndir; ən yaxşı nümunə internetdir.

Uğur üçün **strukturlu və sistemli dizayn** lazımdır. Müasir metodlara baxmayaraq, uğursuz layihələrin sayı hələ də çoxdur. Səhvləri mümkün qədər **erkən mərhələdə** tapmaq və aradan qaldırmaq lazımdır. Bu erkən mərhələlərdən ikisi:

- **Requirements engineering** (tələblərin mühəndisliyi)
- **Software architecture** (proqram arxitekturası)

Ernst Denert (metodik proqram inkişafının "atalarından" biri) arxitekturanı proqram mühəndisliyinin "ən yüksək" fənni adlandırıb.

## 1.1 Software engineering-in bir hissəsi kimi arxitektura

### "Software crisis" və 1968-ci il

1960-cı illərdə proqram layihələrindəki problemlər artıq görünürdü və buna **"software crisis"** (proqram təminatı böhranı) deyirdilər. 1968-ci ilin oktyabrında NATO Almaniyanın Garmisch şəhərində 62 ekspertin iştirakı ilə konfrans keçirdi. Bu konfrans **müasir software engineering-in doğuşu** sayılır.

İnşaat kimi minillik təcrübəsi olan fənlərlə müqayisədə software engineering çox gəncdir, arxitektura isə ondan da gəncdir. Arxitektura haqqında nəşrlərin sayı əsasən 1990-cı illərdən sonra sürətlə artıb.

### Vitruvius: yaxşı arxitekturanın 3 xüsusiyyəti

Roma arxitektoru **Vitruvius** (e.ə. I əsr) "On kitab arxitektura haqqında" əsərində yazırdı ki, yaxşı bina üç şeyi birləşdirir. Kitab bu fikri birbaşa proqram arxitekturasına tətbiq edir:

| Latınca (ingiliscə) | Binada | Proqramda |
| **Utilitas** (usefulness, faydalılıq) | Bina öz funksiyasını yerinə yetirir | Proqram müştərinin və istifadəçilərin **funksional və qeyri-funksional** tələblərini ödəyir |
| **Firmitas** (solidity, möhkəmlik) | Bina dayanıqlı və uzunömürlüdür | Proqram keyfiyyət tələblərinə görə stabildir (məs. eyni anda neçə istifadəçi). Gələcəkdə **sistemi sıfırdan yenidən qurmadan** genişləndirmək mümkündür |
| **Venustas** (elegance, zəriflik) | Bina gözəldir | Xaricdən: istifadəsi intuitivdir. Daxildən: strukturu aydındır, **saxlamaq və inkişaf etdirmək asandır** |

!img assets/images/cpsa_f/f1-vitruvius.webp | Şəkil 1.1. Vitruvius-un 3 meyarı həm binaya, həm proqrama aiddir: Utilitas (faydalılıq), Firmitas (möhkəmlik), Venustas (zəriflik)

Arxitektin əsas işi bu üç xüsusiyyəti **balanslaşdırmaqdır**. Biri digərinin hesabına həddən artıq güclənməməlidir.

>> Yadda saxla
> Utilitas = işləyir və tələbləri ödəyir. Firmitas = stabil və genişlənə bilir. Venustas = istifadəsi rahat, kodu başa düşülən.

## 1.2 iSAQB nədir?

Arxitektura gənc fənn olduğu üçün onun dəqiq hüdudları və arxitektin vəzifələri haqqında müxtəlif fikirlər var. Arxitektin vəzifələri layihədən layihəyə fərqli müəyyən edilir və layihə boyu dəyişə bilir.

Digər fənlərdə isə (testing, requirements engineering, project management) artıq standart təlim proqramları var:

| Fənn | Təşkilat |
| Testing | ISTQB |
| Requirements engineering | IREB |
| Project management | PMI |

Arxitektura üçün belə standartı yaratmaq məqsədilə **2008-ci ildə** biznes, sənaye və elm sahəsindən ekspertlər **iSAQB**-ni (International Software Architecture Qualification Board) qurdular. Bu, Almaniya qanunu ilə qeydiyyatdan keçmiş birlikdir (iSAQB e.V.).

**iSAQB-nin məqsədi:** proqram arxitektlərinin təlimi və sertifikatlaşdırılması üçün **məhsuldan və istehsalçıdan asılı olmayan** (product- and manufacturer-independent) standartlar müəyyən etmək.

Standart təlimin faydası: terminlərdəki qarışıqlığı aradan qaldırır. Bundan arxitektlər, şirkətlər və təlim təşkilatları qazanır.

### Sertifikat səviyyələri

| Səviyyə | Nədir | Şərtlər |
| **Foundation Level (CPSA-F)** | Arxitekt üçün bütün əsas bilik sahələri: vəzifələr, metodlar, texnikalar; həm texniki, həm təşkilati və sosial amillər | Kurs tövsiyə olunur, amma məcburi deyil. Çoxseçimli imtahan |
| **Advanced Level (CPSA-A)** | Foundation mövzularını dərinləşdirir, modul şəklindədir (məs. Architecture Documentation, Soft Skills) | Lisenziyalı kurslar və praktiki imtahan |
| **Expert Level** | Təcrübəli arxitektlər üçün ixtisaslaşmış modullar | Kitab yazılanda hələ planlaşdırılırdı |

Sertifikatı **müstəqil qurumlar** verir (iSAQB özü imtahan keçirmir). Foundation imtahanı iSAQB-nin hazırladığı **açıq olmayan sual kataloqundan** seçilmiş suallarla aparılır.

## 1.3 Foundation və Advanced Level

### Advanced Level (qısa)

Advanced səviyyə 3 kompetensiya sahəsindən ibarətdir:

- **Methodical competence** (metodik): texnologiyadan asılı olmayan, sistemli yanaşma bacarıqları
- **Technical competence** (texniki): dizayn problemlərini texnologiya ilə həll etmək
- **Communicative competence** (kommunikativ): ünsiyyət, təqdimat, iclas bacarıqları

Advanced üçün şərtlər:

- CPSA-F sertifikatı
- IT sahəsində ən azı **3 il** təcrübə
- Ən azı **2 fərqli** IT sistemin dizayn və inkişafında iştirak
- Hər üç sahədən cəmi ən azı **70 kredit**, hər sahədən minimum **10 kredit**

İmtahan: verilmiş tapşırığı həll etmək və həlli iki müstəqil imtahançı ilə müzakirə etmək.

### Foundation Level: nə öyrədilir?

Kurrikulumun əhatə etdiyi bilik:

- Arxitekturanın **tərifi və əhəmiyyəti**
- Arxitektin **vəzifələri və məsuliyyəti**
- Arxitektin layihədəki **rolu**
- Arxitektura yaratmaq üçün müasir **metod və texnikalar**

Qazanılan bacarıqlar:

- Vacib arxitektura qərarlarını digər tərəflərlə (requirements, project management, testing, development) **razılaşdırmaq**
- Arxitekturanı **view-lar, architectural patterns və texniki konseplər** əsasında sənədləşdirmək və izah etmək
- Kiçik və orta sistemlər üçün dizaynın əsas addımlarını **müstəqil** yerinə yetirmək

Foundation səviyyəsi sənə **kifayət qədər detallı tələblər sənədi** əsasında kiçik və orta sistemlər üçün arxitektura dizayn etmək və sənədləşdirmək biliyini verir. Bu arxitektura sonra implementasiya üçün şablon olur.

!img assets/images/cpsa_f/01-02-isaqb-levels.webp | Şəkil 1.2. iSAQB sertifikat səviyyələri və Foundation kurrikulumunun əhatə etdiyi sahələr

### Kurrikulumun 4 əsas sahəsi

Kitabdakı Fig. 1–4 kurrikulumun hissələrini göstərir:

- **Basic Terms** (əsas anlayışlar) → kitabda Fəsil 2
- **Design and Development** (dizayn və inkişaf) → Fəsil 3
- **Description and Communication** (təsvir və ünsiyyət) → Fəsil 4
- **Architecture and Quality** (arxitektura və keyfiyyət) → Fəsil 5
- **Examples** (nümunələr) → bütün fəsillərdə

İmtahan sualları **multiple-choice** formatındadır, ona görə nəticə obyektiv ölçülür. Kitab da qeyd edir: imtahan bacarığını "kağız üzərində" yoxlayır, real işdə özünü sübut etmək sənin işindir.

## 1.4 Kitabın məqsədi

- CPSA-F imtahanından keçmək üçün lazım olan biliyin **qısa xülasəsi**
- İmtahana hazırlıq üçün **istinad kitabı** (reference manual)
- Əsas diqqət **metodik bilik və bacarıqlardadır**. Konkret texnologiyalar və alətlər standart təlimə daxil deyil
- UML kimi notasiyalar **yalnız nümunədir**, məcburi deyil
- Konkret proses modeli (məs. Scrum, V-model) təsvir edilmir, yalnız nümunələr verilir

## 1.5 Ön şərtlər (prerequisites)

Kitab və kurrikulum bunları **artıq bildiyini** fərz edir (imtahanda bunlar ayrıca öyrədilmir):

- Bir neçə il **praktiki proqramlaşdırma** təcrübəsi
- Ən azı bir **high-level proqramlaşdırma dilini** yaxşı bilmək (sənin halında C#)
- **Modeling, abstraction və UML** əsasları: xüsusən **class, package, component, sequence** diaqramları və onların koda necə uyğun gəldiyi
- Texniki sənədləşmə təcrübəsi (kod, sistem dizaynı, texniki konseplər)
- Müxtəlif test səviyyələrində **testing metodologiyası**

Faydalı olanlar: **obyekt yönümlü** proqramlaşdırma, **paylanmış tətbiqlər** (client-server, web) təcrübəsi.

>> Sənin üçün praktiki məsləhət
> UML diaqramlarını (class, component, sequence, deployment) bir az təzələ. Fəsil 4-də view-lar UML ilə göstərilir və imtahanda diaqramı oxumağı bilmək lazımdır.

## 1.6 Oxu bələdçisi (Reader's guide)

| Fəsil | Nə var |
| 2 | Əsas terminlər, "view" anlayışı ilk dəfə burada gəlir |
| 3 | Praktiki dizayn: prosesin variantları, patterns (layers, pipes and filters, MVC), prinsiplər (coupling, cohesion, separation of concerns) |
| 4 | Sənədləşmə və ünsiyyət: iSAQB view modeli, cross-cutting concerns, hədəf auditoriyaya görə yazmaq |
| 5 | Keyfiyyət: quality characteristics, **ATAM**, **quality tree**, keyfiyyətlər arasında **kompromislər** (trade-offs), qiymətləndirmə və riskler |
| 6 | Alətlər (Side Note, imtahanda yoxdur) |
| Əlavələr | Nümunə suallar, abbreviaturlar, glossary, ədəbiyyat |

Kitabın tövsiyəsi: ümumi oxu üçün **Fəsil 2-ni diqqətlə oxu**, sonra maraqlı mövzulara keç. İmtahan üçün isə 2–5 hamısı vacibdir.

## 1.7 Hədəf auditoriya

- iSAQB sertifikatına hazırlaşanlar və kurs iştirakçıları (əsas auditoriya)
- Arxitektura terminləri ilə tanış olmaq istəyən IT mütəxəssisləri və tələbələr
- Layihə menecerləri, product menecerlər və qərar verənlər (ümumi təsəvvür üçün)

---

## İmtahan formatı (kitabın Əlavə A-sından xülasə)

Kitabın əlavəsində imtahan qaydalarından çıxarış var. Qısa xülasə:

- Təxminən **45 multiple-choice** sual, hər (alt)sual **1–3 bal**
- Keçmək üçün toplana bilən balların **ən azı 60%-i** lazımdır
- İmtahanda **heç bir köməkçi vəsait** (kitab, qeyd) olmur
- Suallar kurrikulumun **R1** (bacarıqlar, "must know") və **R2** (bilik) bölmələrindən gəlir. **R3** imtahanda olmur
- Çox vaxt "**ən uyğun**" (best fitting) cavab soruşulur: digər variantlar da qismən düz ola bilər, amma "daha zəif"dir

### Sual növləri

| Növ | Nədir | Bal |
| **Type A** (single choice) | Bir doğru və ya ən yaxşı cavabı seç | Düz cavab = bal |
| **Type P** (pick from many) | Sualda deyilən sayda doğru cavabı seç | Hər düz +, hər səhv − (proporsional). Boş buraxmaq neytraldır |
| **Type K** (choose category) | Hər variant üçün iki (bir-birini istisna edən) kateqoriyadan birini seç, məs. "olmalıdır / olmamalıdır" | Hər sətir proporsional bal alır, səhv sətir bal çıxır |

>> Type P üçün taktika
> Əmin olmadığın variantı seçmə. Səhv seçim düz seçimin balını silir, boş buraxmaq isə heç nə itirmir. Məsələn, 2 cavab tələb olunur: 1 düz + 1 səhv = 0 bal, yalnız 1 düz = 1 bal.
> P və K suallarında mənfi bal sualın daxilində qalır: bir sual üzrə ən az 0 bal alırsan. Amma tələb olunandan **çox** variant işarələsən, bütün sual 0 bal olur.

## Fəsil 1 terminləri

| İngiliscə | Azərbaycanca | Qısa izah |
| software crisis | proqram təminatı böhranı | 1960-larda layihələrin uğursuzluğu problemi |
| software engineering | proqram mühəndisliyi | 1968 NATO konfransı ilə başlayan fənn |
| requirements engineering | tələblərin mühəndisliyi | Tələbləri toplamaq, təhlil etmək, sənədləşdirmək |
| utilitas / firmitas / venustas | faydalılıq / möhkəmlik / zəriflik | Vitruvius-un yaxşı arxitektura üçün 3 meyarı |
| functional requirement | funksional tələb | Sistem **nə** etməlidir |
| non-functional (quality) requirement | qeyri-funksional (keyfiyyət) tələbi | Sistem **necə** etməlidir (sürət, təhlükəsizlik və s.) |
| iSAQB | Beynəlxalq Proqram Arxitekturası İxtisas Şurası | 2008, standart təlim və sertifikat |
| CPSA-F | Foundation səviyyəli sertifikat | Kiçik və orta sistemlər üçün arxitektura |
| curriculum / learning goal (LG) | kurrikulum / öyrənmə məqsədi | İmtahan bunlara əsaslanır |
| R1 / R2 / R3 | vaciblik dərəcələri | R1, R2 imtahanda var, R3 yoxdur |

## İmtahan üçün vacib

>> Fəsil 1: təkrar üçün qısa siyahı
> - 1968 NATO konfransı (Garmisch) müasir software engineering-in başlanğıcı sayılır; problem "software crisis" adlanırdı.
> - Vitruvius-un 3 meyarı: **utilitas** (tələbləri ödəyir), **firmitas** (stabil, genişlənə bilən), **venustas** (istifadəsi intuitiv, daxili strukturu aydın). Arxitektin işi bunları **balanslaşdırmaqdır**.
> - iSAQB 2008-də yaradılıb; məqsədi **vendor-dan asılı olmayan** təlim və sertifikat standartlarıdır.
> - Sertifikatı iSAQB yox, **müstəqil qurumlar** verir. Kurs tövsiyədir, məcburi deyil.
> - Foundation: kiçik və orta sistemlər, kifayət qədər detallı tələblər əsasında arxitektura dizaynı və sənədləşməsi.
> - Kurrikulumun sahələri: Basic Terms, Design and Development, Description and Communication, Architecture and Quality.
> - Konkret texnologiya, alət və notasiya (UML) imtahanın məqsədi deyil; **metodik bilik** əsasdır.
> - İmtahan: ~45 sual, 60% keçid, köməkçi vəsait yoxdur, R1 + R2 mövzuları, A/P/K sual növləri.
