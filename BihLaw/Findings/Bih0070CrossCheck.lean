import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0070, cross-check (MH-312)

Second formalization, written without reading `BihLaw.Findings.Bih0070` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` and
`corpus/state/uputstvo-o-uslovima-i-nacinu-objavljivanja-obavjestenja-i-dostavljanja-izvjestaja-o-postupcima-javnih-nabavki-na-portalu-javnih-nabavki/`.

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; 59/22 and 50/24
applied by the corpus, not an official consolidated text):

* čl. 101 st. 1: "Žalba se izjavljuje: a) u roku od deset dana od dana objave obavještenja u odnosu
  na podatke iz obavještenja o nabavci, odnosno u roku od deset dana od dana objave tenderske
  dokumentacije na sadržaj tenderske dokumentacije; b) u roku od deset dana od dana objave izmjene
  i/ili dopune tenderske dokumentacije u odnosu na sadržaj izmjene i/ili dopune tenderske
  dokumentacije; …"
* čl. 101 st. 5: in the "konkurentski zahtjev" the appeal is lodged within five days "od: a) objave
  konkurentskog zahtjeva; …"; st. 4 (negotiated procedure without notice, Annex II services) and
  st. 6 (no appeal in the direct agreement) are special rules too. So st. 1 tač. a, b govern the
  procedures with a published notice and tender documents: open, restricted, negotiated with notice,
  competitive dialogue.
* čl. 101 st. 7: "Žalilac koji je propustio izjaviti žalbu prema odredbama st. (1) do (5) ovog
  člana gubi pravo tražiti ispitivanje zakonitosti po istom osnovu, u kasnijoj fazi postupka."
* čl. 100 st. 1, 2: the contracting authority checks within five days whether the appeal is
  "blagovremena" and rejects a late one by a conclusion.

**The bylaw.** Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o
postupcima javnih nabavki na Portalu javnih nabavki (Službeni glasnik BiH 80/22), adopted by the
director of the Agency under ZJN čl. 36 st. 2, 74 st. 3, 75 st. 1 and 90 st. 6 (none of them on
appeals):

* čl. 2 tač. b: a "Korisnik Portala" is an economic operator (ZJN čl. 2 st. 1 tač. c).
* čl. 8 st. 2: "Tenderska dokumentacija se objavljuje istovremeno sa obavještenjem o nabavci."
* čl. 9 st. 1: the economic operator "preuzima tendersku dokumentaciju sa Portala".
* čl. 9 st. 2: "Tenderska dokumentacija, izmjene i/ili dopune tenderske dokumentacije, mogu se
  preuzeti više puta za isti postupak javne nabavke. Ako korisnik Portala preuzme tendersku
  dokumentaciju, izmjene i/ili dopune tenderske dokumentacije, za isti postupak javne nabavke više
  puta, rok za žalbu iz člana 101. stav (1) tačka a) i b) Zakona računa se od prvog preuzimanja
  tenderske dokumentacije, odnosno izmjena i/ili dopuna tenderske dokumentacije."

**The collision.** In an open procedure the tender documents are published on the Portal on day 0.
An economic operator registered on the Portal downloads them first on day 4 and again on day 6, and
wants to appeal against their content. The law fixes the last day of the appeal deadline at day 10
(ten days from publication); the Uputstvo at day 14 (ten days from the first download). An appeal
lodged on day 12 is late under the law (rejected, čl. 100 st. 2; the right lost, čl. 101 st. 7) and
timely under the Uputstvo. No single deadline honours both. A bylaw against its law, neither
yielding: genuine (`conflict`); the law is the one to apply (`law_prevails`).

**Readings.**

* Each norm is read as a duty on whoever applies the deadline (the contracting authority under
  čl. 100, the URŽ): the conduct is the last day of the deadline it applies. Counting of days
  (whether the day of publication counts) is the same under both and not modelled.
* The Uputstvo's condition "više puta" (downloaded more than once) is encoded (`downloads ≥ 2`);
  what it means for a single download is not modelled.
* `document` covers tač. a (the tender documents) and tač. b (an amendment); the first half of
  tač. a (the data of the notice itself, from the notice's publication) is left out: the Uputstvo
  speaks of downloads of documents, and the witness is an appeal against the tender documents.
* The procedure condition (st. 1 rather than st. 4, 5, 6) is put in both norms alike: the
  Uputstvo moves the start of the very deadline of st. 1 tač. a and b.
* No priority clause in either text; čl. 123 st. 1 of the law (notices "propisan je Uputstvom")
  delegates the manner of publication, not the appeal deadlines, and is not read as a `yields`.
-/

namespace BihLaw.Findings.Bih0070CrossCheck

open BihLaw

/-- The procedures of the law (čl. 2 st. 1, čl. 87). -/
inductive Procedure where
  | open
  | restricted
  | negotiatedWithNotice
  | negotiatedWithoutNotice
  | competitiveDialogue
  | competitiveRequest
  | directAgreement
  deriving Repr, DecidableEq

/-- The procedures whose appeals against the tender documents fall under čl. 101 st. 1 (not st. 4,
5, 6). -/
def Procedure.underArt101Para1 : Procedure → Bool
  | .open | .restricted | .negotiatedWithNotice | .competitiveDialogue => true
  | _ => false

/-- What the appeal attacks. -/
inductive Document where
  /-- the tender documents (čl. 101 st. 1 tač. a, second half) -/
  | tenderDocuments
  /-- an amendment of the tender documents (tač. b) -/
  | amendment
  deriving Repr, DecidableEq

/-- An appeal against the content of published tender documents (or their amendment), by an
economic operator. Days are counted from any fixed origin. -/
structure Situation where
  procedure : Procedure
  document : Document
  /-- the day the document was published on the Portal ("dan objave") -/
  publishedDay : Nat
  /-- the appellant is a registered Portal user (Uputstvo čl. 2 tač. b) -/
  portalUser : Bool
  /-- how many times the appellant downloaded the document from the Portal -/
  downloads : Nat
  /-- the day of the appellant's first download -/
  firstDownloadDay : Nat
  deriving Repr, DecidableEq

/-- The last day of the appeal deadline applied to the appeal. -/
abbrev LastDay := Nat

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def uputstvoSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o postupcima javnih nabavki na Portalu javnih nabavki",
    gazette := "Službeni glasnik BiH 80/22", article }

/-- ZJN čl. 101 st. 1 tač. a (tender documents) and tač. b (their amendment), with st. 4–6 left
aside by `underArt101Para1`. Conditions: an appeal "na sadržaj tenderske dokumentacije" or "u odnosu
na sadržaj izmjene i/ili dopune" in a procedure under st. 1. Duty: the deadline is "deset dana od
dana objave". -/
def fromPublication : Norm Situation LastDay :=
  { source := lawSrc "čl. 101 st. 1 tač. a, b",
    scope := fun s => s.procedure.underArt101Para1 = true,
    deontic := .duty fun s d => d = s.publishedDay + 10 }

/-- Uputstvo čl. 9 st. 2. Conditions: the same appeal (the deadline "iz člana 101. stav (1) tačka a)
i b) Zakona"), by a "korisnik Portala" who downloaded the document "više puta". Duty: the deadline
"računa se od prvog preuzimanja". -/
def fromFirstDownload : Norm Situation LastDay :=
  { source := uputstvoSrc "čl. 9 st. 2",
    scope := fun s => s.procedure.underArt101Para1 = true ∧ s.portalUser = true ∧ 2 ≤ s.downloads,
    deontic := .duty fun s d => d = s.firstDownloadDay + 10 }

/-- The witness: an open procedure, tender documents published on day 0, downloaded by a Portal
user on day 4 and again on day 6. -/
def witness : Situation :=
  { procedure := .open, document := .tenderDocuments, publishedDay := 0, portalUser := true,
    downloads := 2, firstDownloadDay := 4 }

theorem collide : Collide fromPublication fromFirstDownload witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨⟨rfl, rfl, by decide⟩, fun e he => by cases he⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have h : (10 : Nat) = 14 := (show d = 10 from h1).symm.trans (show d = 14 from h2)
  omega

/-- The two deadlines differ whenever the first download comes after publication, in any procedure
under st. 1 and for amendments too, not only in the witness. -/
theorem collide_whenever_later (s : Situation) (hp : s.procedure.underArt101Para1 = true)
    (hu : s.portalUser = true) (hd : 2 ≤ s.downloads) (hl : s.publishedDay < s.firstDownloadDay) :
    Collide fromPublication fromFirstDownload s := by
  refine ⟨⟨hp, fun e he => by cases he⟩, ⟨⟨hp, hu, hd⟩, fun e he => by cases he⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have h : s.publishedDay + 10 = s.firstDownloadDay + 10 :=
    (show d = s.publishedDay + 10 from h1).symm.trans (show d = s.firstDownloadDay + 10 from h2)
  omega

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled :
    ¬ Settled fromPublication fromFirstDownload ∧ ¬ Settled fromFirstDownload fromPublication :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails fromPublication fromFirstDownload witness :=
  (superior_beats_posterior (a := fromPublication) (b := fromFirstDownload) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Tender documents of an open procedure published on day 0 and downloaded by a Portal user on
days 4 and 6: the law's deadline for an appeal against their content ends on day 10, the
Uputstvo's on day 14. -/
theorem conflict : GenuineConflict fromPublication fromFirstDownload :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0070CrossCheck
