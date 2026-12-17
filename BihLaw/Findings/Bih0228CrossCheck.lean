import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0228, cross-check (MH-470)

Second formalization, written without reading `BihLaw.Findings.Bih0228` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-470 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/`,
`corpus/rs/pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-nepokretnosti-republike-srpske/` and
`corpus/rs/zakon-o-opstem-upravnom-postupku/`.

**The law.** Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12,
110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23); čl. 89a inserted by
110/16 and replaced as a whole by 90/23 čl. 27:

* čl. 89a st. 1: "Komisija za izlaganje sprovodi i skraćeni postupak u skladu sa Zakonom o opštem
  upravnom postupku, u sljedećim slučajevima: a) … b) kada su podaci u zemljišnoj knjizi i katastarskom
  operatu identični, … g) kada za određene nepokretnosti ne postoji zemljišna knjiga ili kada zemljišnu
  knjigu ne vodi i ne održava stvarno nadležni organ, a postoji katastar nepokretnosti uspostavljen na
  osnovu premjera u Gaus–Krigerovoj projekciji, d) …"
* čl. 89a st. 3: "Protiv rješenja iz stava 2. ovog člana može se izjaviti žalba komisiji za izlaganje,
  u roku od 15 dana od dana dostavljanja rješenja."
* čl. 89a st. 4: "… komisija za izlaganje obavezno sprovodi poseban ispitni postupak …"
* čl. 89a st. 5: "Nakon sprovođenja postupka iz stava 4. ovog člana, komisija za izlaganje može uvažiti
  zahtjev iz žalbe i donijeti novo rješenje."
* čl. 89a st. 6: "Kada komisija za izlaganje koja je donijela rješenje utvrdi da je podnesena žalba
  dopuštena, blagovremena i izjavljena od ovlašćenog lica, a nije novim rješenjem zamijenila rješenje
  koje se žalbom pobija, dužna je bez odlaganja, a najkasnije u roku od osam dana od dana prijema
  žalbe, poslati žalbu Republičkoj upravi za geodetske i imovinsko-pravne poslove na rješavanje."
* Before 90/23, čl. 89a st. 5 (110/16) read "… te na osnovu utvrđenog činjeničnog stanja u tom postupku
  donosi novo rješenje", the bylaw's words; 90/23 (published 9 October 2023, in force 17 October 2023)
  rewrote it.

**The general procedure law it refers to.** Закон о општем управном поступку (Službeni glasnik
Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18): čl. 220 st. 1 "Ако орган који је донео решење
нађе да је жалба основана, а није потребно спроводити нов испитни поступак, може се ствар решити
друкчије и новим решењем заменити решење које се жалбом побија."; čl. 222 "… првостепени орган је дужан
да спроведе тај поступак. Након спровођења поступка првостепени орган може уважити захтев из жалбе и
донети ново решење."; čl. 223 st. 1, the duty to forward an appeal not so replaced within eight days.

**The bylaw.** Правилник о начину оснивања и одржавања катастра непокретности Републике Српске
(Službeni glasnik Republike Srpske 11/14, 25/14, 31/15); čl. 48a inserted by 31/15:

* čl. 48a st. 1: the same cases, tač. g reading "да за одређене непокретности не постоји земљишна
  књига, а постоји катастар непокретности успостављен на основу премјера у Гаус–Кригеровој пројекцији
  и гдје је посједник уписан у складу са ваљаним правним основом".
* čl. 48a st. 4: "Против рјешења из става 2. овог члана може се изјавити жалба Комисији у року од 15
  дана од дана достављања рјешења."
* čl. 48a st. 5: "У случају из става 4. овог члана, Комисија обавезно спроводи посебан испитни поступак
  у складу са одредбама Закона о премјеру и катастру Републике Српске (… број 6/12) и одредбама овог
  правилника, те на основу утврђеног чињеничног стања у том поступку доноси ново рјешење."

**The collision.** In a shortened procedure (say tač. b: land register and cadastral data identical)
the Commission's decision is appealed to it in time, by an authorized person; it conducts the special
examination procedure and the facts it establishes do not support the appeal. The bylaw: the
Commission issues a new decision. The law: the Commission may issue a new decision only by upholding
the appeal; not having replaced the decision, it must send the appeal to the Administration within
eight days. A new decision and no new decision exclude each other: a duty conflict, between a law
and its bylaw, so genuine (`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *"može uvažiti zahtjev iz žalbe i donijeti novo rješenje" a contrario.* The law gives the Commission
  the power to issue a new decision on the appeal only together with upholding it, as ZUP čl. 220 and
  222 give it to any first-instance body (čl. 89a st. 1: "u skladu sa Zakonom o opštem upravnom
  postupku"). An appeal not upheld is decided by the second-instance body: st. 6 sends it to the
  Administration "na rješavanje". So, in the case not upheld, the law's compliance is no new decision
  and the appeal forwarded within eight days. This is a reading and is the one the claim states ("a
  new decision only to uphold the appeal").
* *Without the a contrario reading* the law still allows the Commission to forward the appeal without
  a new decision (st. 6 presupposes it: "a nije novim rješenjem zamijenila"), which the bylaw's duty
  does not: `conflict_permission` proves that permission conflict on the same witness. Either reading
  gives a genuine conflict.
* *Not upheld.* Whether the established facts support the appeal is the outcome of the special
  examination, written as the situation's `appealUpheld`; the witness is a case where they do not. It
  is a finding of fact on the evidence, not a vague legal term, so it is not an `OpenTerm`.
* *The cases.* The two lists of st. 1 agree on tač. a, b, v and d; tač. g differs (the bylaw requires a
  possessor entered on a valid legal basis, the law adds a land register not kept by the competent
  body). The situation lists the cases apart (`ShortCase`) and each norm takes its own list; the witness
  is tač. b, in both.
* *Admissible, timely, authorized.* The law's st. 6 duty needs it; the bylaw's st. 5 does not say it,
  so only the law's scope carries it (the ranks differ, so this asymmetry gives no *specialis*).
* *Dates.* The collision exists since 90/23 (17 October 2023); before, the law's st. 5 had the bylaw's
  words. Not dated in Lean. čl. 179v st. 3 (90/23) keeps the bylaws "do usklađivanja" without saying
  that they prevail; not a `yields` (see BIH-0226's cross-check).
-/

namespace BihLaw.Findings.Bih0228CrossCheck

open BihLaw

/-- The cases of the shortened procedure, as the two lists of st. 1 word them. -/
inductive ShortCase where
  /-- tač. a: land-register data taken over from a cadastral operate established under the earlier laws -/
  | a
  /-- tač. b: land-register and cadastral data identical -/
  | b
  /-- tač. v: identical but for parcel numbers, the parcel unchanged -/
  | v
  /-- tač. g: no land register, a Gauss-Krüger cadastre, the possessor entered on a valid legal basis -/
  | gNoRegisterValidBasis
  /-- tač. g: no land register, a Gauss-Krüger cadastre, the possessor not entered on a valid basis -/
  | gNoRegisterOther
  /-- tač. g of the law only: the land register not kept by the competent body, a Gauss-Krüger cadastre -/
  | gRegisterNotKept
  /-- tač. d: the immovable entered in the book of deposited contracts -/
  | d
  /-- none of the cases -/
  | none
  deriving Repr, DecidableEq

/-- Law čl. 89a st. 1 (90/23). -/
def ShortCase.underLaw : ShortCase → Bool
  | .none => false
  | _ => true

/-- Bylaw čl. 48a st. 1 (31/15). -/
def ShortCase.underBylaw : ShortCase → Bool
  | .a | .b | .v | .gNoRegisterValidBasis | .d => true
  | _ => false

/-- An appeal against the Commission's decision in the shortened procedure. -/
structure Appeal where
  case : ShortCase
  /-- the decision was delivered and appealed to the Commission within 15 days of delivery -/
  appealWithin15Days : Bool
  /-- the appeal is admissible, timely and lodged by an authorized person (law čl. 89a st. 6) -/
  admissibleTimelyAuthorized : Bool
  /-- the special examination procedure was conducted (law st. 4, bylaw st. 5) -/
  examinationDone : Bool
  /-- the facts established support the appeal's request, and the Commission upholds it -/
  appealUpheld : Bool
  deriving Repr, DecidableEq

/-- What the Commission does with the appeal. -/
structure Handling where
  /-- it issues a new decision -/
  newDecision : Bool
  /-- it sends the appeal to the Administration within eight days of receipt -/
  forwardedWithin8Days : Bool
  deriving Repr, DecidableEq

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The law's conditions for st. 5 and 6: a case of st. 1, an appeal under st. 3, the examination of
st. 4 conducted, and the appeal admissible, timely and by an authorized person (st. 6). -/
def lawAppeal (a : Appeal) : Prop :=
  a.case.underLaw = true ∧ a.appealWithin15Days = true ∧ a.examinationDone = true ∧
    a.admissibleTimelyAuthorized = true

/-- Law čl. 89a st. 5 (a contrario, read with ZUP čl. 220 and 222) and st. 6 (90/23). "… komisija za
izlaganje može uvažiti zahtjev iz žalbe i donijeti novo rješenje." / "Kada komisija … utvrdi da je
podnesena žalba dopuštena, blagovremena i izjavljena od ovlašćenog lica, a nije novim rješenjem
zamijenila rješenje …, dužna je … najkasnije u roku od osam dana … poslati žalbu Republičkoj upravi …
na rješavanje." Conditions: as `lawAppeal`, and the appeal not upheld. Complying: no new decision,
and the appeal sent to the Administration within eight days. -/
def lawForward : Norm Appeal Handling :=
  { source := zpk "čl. 89a st. 5 (a contrario) i st. 6"
    enacted := 20120203
    scope := fun a => lawAppeal a ∧ a.appealUpheld = false
    deontic := .duty fun _ h => h.newDecision = false ∧ h.forwardedWithin8Days = true }

/-- Law čl. 89a st. 6, read without the a contrario reading of st. 5: the Commission may leave the
decision unreplaced and send the appeal on. Conditions: `lawAppeal`. -/
def lawMayForward : Norm Appeal Handling :=
  { source := zpk "čl. 89a st. 6"
    enacted := 20120203
    scope := lawAppeal
    deontic := .permission fun _ h => h.newDecision = false ∧ h.forwardedWithin8Days = true }

/-- Bylaw čl. 48a st. 5 with st. 4. "У случају из става 4. овог члана, Комисија обавезно спроводи
посебан испитни поступак … те на основу утврђеног чињеничног стања у том поступку доноси ново
рјешење." Conditions: a case of the bylaw's st. 1, an appeal to the Commission within 15 days (st. 4).
Complying: a new decision. -/
def bylawNewDecision : Norm Appeal Handling :=
  { source := pravilnik "čl. 48a st. 5"
    enacted := 20140301
    scope := fun a => a.case.underBylaw = true ∧ a.appealWithin15Days = true
    deontic := .duty fun _ h => h.newDecision = true }

/-- Tač. b, an admissible appeal in time, the examination conducted, the appeal not upheld. -/
def witness : Appeal :=
  { case := .b, appealWithin15Days := true, admissibleTimelyAuthorized := true,
    examinationDone := true, appealUpheld := false }

theorem collide : Collide bylawNewDecision lawForward witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl⟩,
    fun h ⟨hb, hl, _⟩ => by rw [hb] at hl; cases hl⟩

theorem unsettled : ¬ Settled bylawNewDecision lawForward ∧ ¬ Settled lawForward bylawNewDecision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawForward bylawNewDecision witness :=
  (superior_beats_posterior (a := lawForward) (b := bylawNewDecision) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- In a shortened procedure (tač. b), the Commission's decision is appealed to it in time by an
authorized person; after the special examination the established facts do not support the appeal.
The bylaw has the Commission issue a new decision (čl. 48a st. 5); the law lets it issue a new decision
only by upholding the appeal and otherwise has it send the appeal to the Administration within eight
days (čl. 89a st. 5 and 6). -/
theorem conflict : GenuineConflict bylawNewDecision lawForward :=
  ⟨witness, collide, unsettled⟩

/-- The weaker reading of the law (st. 6 only, a permission to forward without a new decision) still
collides with the bylaw's duty on the same witness. -/
theorem conflict_permission : GenuineConflict bylawNewDecision lawMayForward :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      ⟨{ newDecision := false, forwardedWithin8Days := true }, ⟨rfl, rfl⟩, fun h => by cases h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where the appeal is upheld, the a contrario reading gives the law no duty, so no collision with it
(the bylaw's new decision is then the law's own option). -/
theorem no_collision_if_upheld (a : Appeal) (h : a.appealUpheld = true) :
    ¬ Collide bylawNewDecision lawForward a := by
  intro ⟨_, ⟨⟨_, h'⟩, _⟩, _⟩
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0228CrossCheck
