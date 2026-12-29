# Sources: records that cover several legal orders: Personal data, biometrics and video surveillance in the FBiH, its cantons and Brčko

Part of `corpus/sources/several.md`, which names the other parts.

## Personal data, biometrics, video surveillance: titles and gazettes (MH-2856)

Follow-up of the inventory MH-2787. Searched on 2026-12-29. Nothing was ingested here; the acts below are to be read from these
sources in the issues named. "Sha" is the beginning of the file's SHA-256 on that day.

### The acts the inventory knew by title only

| Act | Result | Next step |
|---|---|---|
| FBiH: Pravilnik o načinu prikupljanja, čuvanja i saopštavanja ličnih podataka o darovaocima i primaocima organa i tkiva u svrhu liječenja, Federal Ministry of Health, 3/14 | **Unavailable**, see below | None |
| FBiH: Uredba o poslovima tehničke zaštite koji se odnose na upotrebu alarmnih sistema, videonadzora ili drugih tehničkih sredstava i opreme te poslove intervencije u slučaju aktiviranja alarmnog sistema, 72/15 (item 1294, 54 articles) | **Readable**: fbihvlada.gov.ba `bosanski/zakoni/2015/uredbe/23.html` (windows-1250, sha `51e355f8accaa777`); gazette issue uip-zzh.com `files/zakoni/79/72-15.pdf` (9 pages, text layer, sha `56a24ee75aea5bb6`) | **Ingested** (MH-2920), `fbih--security-agencies.md` |
| FBiH: Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine 78/08, 67/13, which the decree implements | **Readable**: fbihvlada.gov.ba `bosanski/zakoni/2008/zakoni/33bos.htm`, `bosanski/zakoni/2013/zakoni/29bos.html`; gazette copy of 78/08 (17 pages, sha `538435e8af51c999`) on propisi.ks.gov.ba, in the Internet Archive | **Ingested** (MH-2920), `fbih--security-agencies.md` |
| KS: Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija, 25/19 (34 articles) | **Readable**: propisi.ks.gov.ba `files/25-19.pdf`, Internet Archive copy of 2024 (4 pages, old YU font, sha `6e33bf1748af4630`) | MH-2921 |
| KS: its amendment 19/22 (from p. 14) | **Readable**: the same site and archive, `files/19-22_1.pdf` (2 pages of images, no text layer, sha `0d709ce025a1db5a`) | MH-2921 |
| KS: the law it implements, 18/19, 12/22; not in the corpus | **Readable**: one PDF of mpu.ks.gov.ba with both (11 pages, sha `75115004a06798a4`) | MH-2921 |

Rulebook 3/14. It rests on the law on transplantation 75/09, čl. 13 st. 4. Sought without a text on: the law and transplant centre pages
of fmoh.gov.ba (they hold only the law 75/09, 95/17, 53/24); the ministry's list of acts in force of 17.2.2023, which names it by title;
the list of ministry regulations of the KS Ministry of Health (`mz.ks.gov.ba/propisi/propisi-ministarstva`, all pages: eight other rulebooks on
transplantation, not this one); the Internet Archive's file lists of fmoh.gov.ba, mz.ks.gov.ba and uip-zzh.com; four web searches in both scripts.
sluzbenilist.ba gives the issue's text to subscribers only.

Not to be used for 72/15: the `.doc` on fmup.gov.ba is the draft of July 2014, with other article numbers. The same site has the rulebook on
technical means and equipment (92/14) only as a working version (98/15 is not its amendment: `fbih--security-agencies.md`).

### Acts found by the search

No canton has a law on personal data, biometrics or video surveillance as such. What binds more than one body are the laws on declaring and
checking the property of holders of public office, with registers of personal data, and one decree on technical protection. None was in the corpus.

| Canton | Acts | Files | Next step |
|---|---|---|---|
| Una-Sana | Law 7/21, 1/22, consolidated text 17/22 (29 articles), 10/23, 20/24; decree on the Register of personal data 20/22, 15/24. FBiH Constitutional Court judgment of 21.10.2025 on 20/24 (upheld): 31/25, item 1856 | sluzbeniglasnikusk.com `do.php?form=download&id=` 534 (`e7e7e8a86ba5cad6`), 563 (`a4863793c5c35b2a`), 581 (`60724f15927f6b7f`), 618 (`a0c641c08c2213c2`), 658 (`a7f617f68d00b668`); 584 (`cb953e4ccdb1363f`), 653 (`cb16cb61f2aebf14`); 710 | **Ingested**, MH-2922 (`canton-unsko-sanski.md`) |
| Tuzla | Law 22/21 (item 1131, 30 articles); decree on the register 7/22; decree on the technical protection of primary and secondary schools 15/23 (item 843, 11 articles) | skupstinatk.gov.ba `Dokumenti/sl_novine/`: `2021/SluzbenenovineTKbroj22-2021.pdf` (`360c06d858608742`), `2022/Sluzbene%20novine%20TK%20BR.%207-2022.pdf` (`94073b0e7c4c4cda`), `2023/Slu%C5%BEbenenovineTKBR.15-20223.pdf` (`401ce2b4e88f5fdf`) | MH-2923 |
| Zenica-Doboj | Law 12/26 (item 470, 29 articles); its decree not yet published in 29/26 | zdk.ba `component/advlisting/?view=download&format=raw&fileId=7856` (`eccc05e563486678`) | **Ingested**, MH-2924 (`canton-zenicko-dobojski.md`) |
| Posavina | Law 10/26 (27 articles); decree on the Register 15/26 | Proton Drive share: `2026/Narodne novine ŽP br.10.pdf` (`97851ec1adb071a1`), `2026/Narodne novine ŽP br. 15.pdf` (`20aa3b00cd90f1b8`) | **Ingested**, MH-2924 (`canton-posavski.md`) |
| Bosnian-Podrinje, Central Bosnia, West Herzegovina | Such a law is only planned, in programmes and strategies printed in the gazettes | | None until one is adopted |
| Herzegovina-Neretva, Canton 10 | None met | | None |

Out of scope, the internal rule of one body each: BPK 4/14, 8/21, 10/21, 4/22, 13/26; ŽP 5/11, 15/21, 17/21, 18/21, 17/22, 2/24;
SBK Ministry of Justice and Administration (2021); police records rulebooks of USK, KS (47/19, title only) and Canton 10; KS municipalities Vogošća 40/19 and Ilijaš
10/19. The other hits on video surveillance were purchases and grants.

### What was searched

The whole text of each issue, not only its contents page, for the words: lični / osobni podaci, podaci o ličnosti / licima / osobama / imovini, privatnost,
video nadzor, biometrija, alarm, tehnička zaštita; headings and citations of acts were then read.

| Gazette | Read | Not read |
|---|---|---|
| Službeni glasnik USK | 1995 to 28/26 (698 files) | 60 scans without text: 1995–2001 and 16/05 (of these only the contents of 1997, nos. 1–4, were looked at); ids 8 and 79 refused (403) |
| Službene novine TK | 1994 to 14/26 (543 files) | |
| Službene novine ZDK | 2013 to 29/26 (278 files) | before 2013 |
| Službene novine BPK | 1997 to 15/26 (338 files) | parts of 1997–2004 |
| Službene novine SBK | the issues its site links, 2013 to 14/26 | 2013 but nos. 1, 2, 4, 5; before 2013; 8/20 after p. 231 of 630 (the file is damaged; its contents pages are read) |
| Narodne novine ŽP | 1996 to 15/26 (288 files) | |
| Narodne novine ŽZH | 1/96 to 27/25 (625 issues, as guest) | 28/25 and 2026, for subscribers |
| Narodne novine HBŽ (Canton 10) | 1996 to 10/25 | scans without text: 1999: 1, 13–15; 2001: 1–3, 10–13; 2002: 7; 2003: 15; 2005: 5; 2006: 2 (contents looked at: nothing); 2010: 3, 8. After 10/25 |
| Službene novine HNK | Not free. Only the Assembly's lists of adopted acts 1998–2024 (`skupstina-hnz-k.ba/popis-usvojenih-akata/`) | Government's and ministries' bylaws; everything after 2024 |
| Službeni glasnik Brčko distrikta | **Unavailable**: `sg.skupstinabd.ba` shows only a login page, also in the Internet Archive; bdcentral.net times out. The Assembly's register of laws has no title on the subject; a web search found no bylaw | the whole gazette |
| Službene novine KS, 2014: 26–53; 2015: 5, 27, 36–43, 45, 46, 49 | **Unavailable**: for all 41 the PDF address of sluzbenilist.ba returns the sign-in page. The archived files of propisi.ks.gov.ba name nothing on the subject from them, which is weak evidence | those issues |
