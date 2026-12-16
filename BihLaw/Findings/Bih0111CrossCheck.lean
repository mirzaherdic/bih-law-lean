import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0111, cross-check (MH-333)

Second formalization, written without reading `BihLaw.Findings.Bih0111` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17 with 19/18, 54/19, 63/24 and 45/25 applied by
hand, MH-318; čl. 231 as amended by 45/25 čl. 36, čl. 265 and čl. 272 unchanged since 4/17).

**The law.** Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19,
63/24, 45/25):

* čl. 231 st. 1: "Agencija donosi odluku o pokretanju postupka restrukturiranja banke kada utvrdi da
  su ispunjeni slјedeći uslovi: 1) da je stanje banke takvo da ona ne može ili vjerovatno neće moći
  nastaviti sa poslovanjem, 2) da nije razumno očekivati da bi bilo koja druga mjera … mogle u
  razumnom roku otkloniti smetnje za nastavak poslovanja banke, … i 3) da je restrukturiranje banke u
  javnom interesu." St. 3 says when a bank "ne može ili vjerovatno neće moći nastaviti sa poslovanjem
  u smislu ovog zakona" (four alternative criteria); st. 4 when restructuring is in the public
  interest.
* čl. 265 st. 1: "Agencija pokreće postupak prinudne likvidacije banke u slјedećim slučajevima: …
  2) ako banka ne može ili vjerovatno neće moći nastaviti poslovanje, a nisu ispunjeni uslovi za
  otvaranje stečajnog postupka i …". St. 4: "Istovremeno sa pokretanjem postupka prinudne likvidacije
  i imenovanjem likvidacionog upravnika Agencija donosi i rješenje o oduzimanju dozvole za rad banke."
* čl. 272 st. 2: "Agencija podnosi prijedlog za otvaranje stečajnog postupka nad bankom istovremeno
  sa oduzimanjem dozvole za rad banci, ako nisu ispunjeni uslovi za restrukturiranje banke i kada
  utvrdi postojanje jednog od slјedećih razloga, ako: 1) je račun banke … blokiran duže od dva radna
  dana, 2) je banka nesolventna … ili 3) … ne ispunjava uslove vezane za kapital … a nisu ispunjeni
  uslovi za likvidaciju." St. 3 gives other cases for a bank already in restructuring.

**The collision.** A bank that cannot continue (say it is illiquid, čl. 231 st. 3 tač. 3), for which
no other measure would help in a reasonable time and whose restructuring is in the public interest,
falls under čl. 231 st. 1: the Agency must open restructuring. It also falls under čl. 265 st. 1
tač. 2: it cannot continue, and the conditions for bankruptcy are not met. The two decisions cannot
both be taken: compulsory liquidation comes with withdrawal of the licence (čl. 265 st. 4), and a
bank in restructuring keeps it (below). So the two duties collide (`collide`).

**Why it is not a genuine conflict (my reading; two readings the text leaves open, below).**
"uslovi za otvaranje stečajnog postupka" in
čl. 265 st. 1 tač. 2 are the conditions of čl. 272 st. 2, and the first of them is "ako nisu
ispunjeni uslovi za restrukturiranje banke". So wherever the conditions of čl. 231 st. 1 hold, the
conditions for bankruptcy do not, and čl. 265 st. 1 tač. 2 applies too (tač. 3 holds for every
licensed bank, below): the restructuring duty
covers a strict part of the liquidation duty's cases (`restructuring_within_liquidation`), the part
where the Agency also finds that no other measure would help and that restructuring is in the public
interest. Within one act, rank and legal order, and with no priority clause either way, the narrower
norm prevails (*lex specialis*): `settled` proves `Settled restructuring liquidation`, so the
collision is no defect (`not_genuine`). The law's design says the same: restructuring is chosen
where its goals "ne bi mogli ostvariti u istoj mjeri sprovođenjem likvidacionog ili stečajnog
postupka" (čl. 231 st. 4), and an insolvent bank's licence is withdrawn "osim u slučaju donošenja
odluke o restrukturiranju banke" (čl. 30 st. 1 tač. 7).

**Readings.**

* *The conditions for bankruptcy.* The law calls the grounds of čl. 272 st. 2 tač. 1 to 3 "razlozi"
  (st. 2, čl. 277 st. 2, čl. 263 st. 4: "razlozi za pokretanje stečajnog postupka"); čl. 265 st. 1
  tač. 2 speaks of "uslovi", and the "uslov" that restructuring is not possible is one of them. Read
  as the grounds only (`liquidationGroundsOnly`), the restructuring duty also reaches banks with a
  ground for bankruptcy (an insolvent bank), the liquidation duty banks without public interest in
  their restructuring, so neither is narrower and the collision is genuine
  (`conflict_if_grounds_only`). The first reading follows the words of čl. 272 st. 2; but čl. 265
  st. 2 itself uses the two words for one thing ("a nisu ispunjeni uslovi za otvaranje stečajnog
  postupka" in tač. 3, "a ne postoje razlozi za otvaranje stečajnog postupka" in tač. 4), so the text
  does not settle it, and the finding is not certified by this cross-check.
* *Liquidation and restructuring exclude each other.* "banka" is a company "koje ima dozvolu za rad
  Agencije" (čl. 2 tač. 1); the licence of a bank in restructuring is withdrawn only once its assets
  and liabilities were transferred and the goals achieved, or once the goals cannot be achieved
  (čl. 30 st. 1 tač. 4 and 5); an insolvent bank's licence is withdrawn "osim u slučaju donošenja
  odluke o restrukturiranju" (tač. 7). So complying with čl. 231 st. 1 means opening restructuring
  over a bank that keeps its licence, and complying with čl. 265 means withdrawing it at once
  (st. 4). That is the clash encoded in `Conduct`.
* *Tač. 3 of čl. 265 st. 1.* Despite the "i" before tač. 3 the paragraph lists "slučajevi"; tač. 1
  (a temporary administrator's report) is plainly a case of its own, as are the four points of st. 2,
  which close the same way. Tač. 3 ("ako nisu ispunjeni uslovi za sprovođenje dobrovolјne
  likvidacije") cannot be a case alone (it would order every sound bank liquidated), so it is a
  condition of tač. 2 (or of both). It is met by every bank `Situation` models: carrying out a
  voluntary liquidation "može započeti samo nakon pribavlјanja saglasnosti Agencije" (čl. 260 st. 5),
  and with that consent "prestaje da važi dozvola za rad banke" (st. 7), so a bank that holds its
  licence (čl. 2 tač. 1) does not meet the conditions for carrying it out. *Revised after the
  comparison:* the first draft of this module said tač. 3 held because a failing bank lacks the funds
  for all its obligations (čl. 260 st. 2); an illiquid bank may well have them, so that argument was
  dropped. Read instead as the general meeting's decision and sufficient funds alone (the consent
  still to come), tač. 3 fails for an illiquid, solvent bank whose shareholders resolve to wind it up,
  the restructuring duty is no longer inside the liquidation duty, and the conflict is genuine
  (`BihLaw.Findings.Bih0111.incomparable` proves that case).
* *"ne može ili vjerovatno neće moći nastaviti".* Both articles use it; čl. 231 st. 3 defines it
  "u smislu ovog zakona", so it is one predicate (`cannotContinue`) for both norms. Only the present
  facts of st. 3 are modelled ("nastupili su", "imovina banke je manja", "nelikvidna", "zatražila");
  the "vjerovatno … uskoro" variants widen both norms alike and are left out of both.
* *Open terms.* čl. 231 st. 1 tač. 2 ("nije razumno očekivati … u razumnom roku") and tač. 3 ("u
  javnom interesu", st. 4: "na odgovarajući način") are determinations of the Agency (`OpenTerm`).
  The collision needs both determined; that the restructuring duty is *strictly* narrower needs one
  failing bank whose restructuring the Agency does not find in the public interest (`licenceCase`).
  The grounds of čl. 272 st. 2 tač. 2 (second branch) and tač. 3 rest on the Agency's forecasts too
  (`imminentInsolvency`, `unableToPay`); the first draft had tač. 3 as a plain `Bool` and left the
  second branch of tač. 2 out, both corrected after the comparison with the first module.
* *Restriction in the situation type.* `Situation` models a bank holding its licence, over which no
  restructuring has been opened and no temporary administration is running (the claim's case), so
  čl. 272 st. 3 and čl. 265 st. 1 tač. 1 and st. 2 do not arise. It is a restriction on both norms
  alike.
-/

namespace BihLaw.Findings.Bih0111CrossCheck

open BihLaw

/-- A bank of Republika Srpska before any decision of the Agency on restructuring, liquidation or
bankruptcy (no restructuring opened, no temporary administration). -/
structure Situation where
  /-- čl. 231 st. 3 tač. 1: grounds for withdrawing its licence under čl. 30 have arisen -/
  licenceGrounds : Bool
  /-- čl. 231 st. 3 tač. 2: its assets are smaller than its liabilities; čl. 272 st. 4: it is then
  "nesolventna" -/
  assetsBelowLiabilities : Bool
  /-- čl. 231 st. 3 tač. 3: it is illiquid -/
  illiquid : Bool
  /-- čl. 231 st. 3 tač. 3: "osim ako joj je za te namjene već odobrena kratkoročna javna finansijska
  podrška" -/
  shortTermSupport : Bool
  /-- čl. 231 st. 3 tač. 4: it has asked for extraordinary public financial support -/
  extraordinarySupport : Bool
  /-- čl. 231 st. 3 tač. 4: the exceptional case of support to a solvent bank (guarantees,
  recapitalisation, under the conditions listed) -/
  supportExceptional : Bool
  /-- čl. 272 st. 2 tač. 1: its account is blocked on a creditor's order for more than two working
  days -/
  accountBlocked : Bool
  /-- čl. 272 st. 2 tač. 3: despite supervisory measures (or those of a temporary administrator) it does
  not meet the capital requirements -/
  capitalShortfall : Bool
  deriving Repr, DecidableEq

/-- The state the Agency's decisions put the bank in. -/
structure Conduct where
  /-- a decision opening restructuring (čl. 231 st. 1) -/
  inRestructuring : Bool
  /-- a decision opening compulsory liquidation (čl. 265 st. 1) -/
  inCompulsoryLiquidation : Bool
  /-- a decision withdrawing its licence -/
  licenceWithdrawn : Bool
  deriving Repr, DecidableEq

def act : String := "Zakon o bankama Republike Srpske"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act,
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- čl. 231 st. 3: "Smatra se da je stanje banke takvo da ona ne može ili vjerovatno neće moći
nastaviti sa poslovanjem u smislu ovog zakona, ako je ispunjen najmanje jedan od slјedećih uslova"
(the present facts of tač. 1 to 4, with the exceptions of tač. 3 and 4). -/
def cannotContinue (s : Situation) : Bool :=
  s.licenceGrounds || s.assetsBelowLiabilities || (s.illiquid && !s.shortTermSupport) ||
    (s.extraordinarySupport && !s.supportExceptional)

/-- čl. 231 st. 1 tač. 2. -/
def noOtherMeasure : OpenTerm Situation :=
  { term := "nije razumno očekivati da bi bilo koja druga mjera banke ili lica iz privatnog sektora ili mjere nadzora, uklјučujući i mjere rane intervencije, ili mjere otpisa ili konverzije instrumenata kapitala i prihvatljivih obaveza, mogle u razumnom roku otkloniti smetnje za nastavak poslovanja banke",
    source := src "čl. 231 st. 1 tač. 2",
    decidedBy := "the Banking Agency of Republika Srpska (its restructuring unit, čl. 221)",
    why := "a forecast of what other measures could achieve 'u razumnom roku', 'uzimajući u obzir sve okolnosti pojedinačnog slučaja'; the law gives no criteria" }

/-- čl. 231 st. 1 tač. 3, st. 4. -/
def publicInterest : OpenTerm Situation :=
  { term := "da je restrukturiranje banke u javnom interesu",
    source := src "čl. 231 st. 1 tač. 3, st. 4",
    decidedBy := "the Banking Agency of Republika Srpska (its restructuring unit, čl. 221)",
    why := "st. 4 asks whether restructuring 'na odgovarajući način' achieves goals of čl. 222 that liquidation or bankruptcy would not achieve 'u istoj mjeri': a weighing of five goals 'jednakog značaja' (čl. 222 st. 2)" }

/-- The conditions of čl. 231 st. 1 ("uslovi za restrukturiranje banke", čl. 272 st. 2). -/
def restructuringConditions (s : Situation) : Prop :=
  cannotContinue s = true ∧ noOtherMeasure.Holds s ∧ publicInterest.Holds s

/-- čl. 272 st. 2 tač. 2, second branch (added after the comparison). -/
def imminentInsolvency : OpenTerm Situation :=
  { term := "postoje objektivne okolnosti na osnovu kojih se utvrđuje da će u kratkom periodu biti nesolventna",
    source := src "čl. 272 st. 2 tač. 2",
    decidedBy := "the Banking Agency of Republika Srpska",
    why := "a forecast; 'u kratkom periodu' is not defined" }

/-- čl. 272 st. 2 tač. 3 (added after the comparison). Its tail, "a nisu ispunjeni uslovi za
likvidaciju", refers back to čl. 265 and is left out: it only narrows a ground no situation used below
relies on. -/
def unableToPay : OpenTerm Situation :=
  { term := "ako procijeni da neće biti sposobna da ispunjava svoje dospjele novčane obaveze",
    source := src "čl. 272 st. 2 tač. 3",
    decidedBy := "the Banking Agency of Republika Srpska",
    why := "the Agency's assessment of the bank's future ability to pay" }

/-- The grounds ("razlozi") of čl. 272 st. 2 tač. 1 to 3. -/
def bankruptcyGrounds (s : Situation) : Prop :=
  s.accountBlocked = true ∨ s.assetsBelowLiabilities = true ∨ imminentInsolvency.Holds s ∨
    (s.capitalShortfall = true ∧ unableToPay.Holds s)

/-- čl. 272 st. 2: the conditions for opening bankruptcy of a bank not in restructuring: "ako nisu
ispunjeni uslovi za restrukturiranje banke i kada utvrdi postojanje jednog od slјedećih razloga". -/
def bankruptcyConditions (s : Situation) : Prop :=
  ¬ restructuringConditions s ∧ bankruptcyGrounds s

/-- čl. 231 st. 1. Conditions: tač. 1 (`cannotContinue`, st. 3), tač. 2 and tač. 3 (open terms).
Duty: "donosi odluku o pokretanju postupka restrukturiranja banke"; the bank keeps its licence
(čl. 2 tač. 1, čl. 30 st. 1 tač. 4, 5, 7). -/
def restructuring : Norm Situation Conduct :=
  { source := src "čl. 231 st. 1",
    scope := restructuringConditions,
    deontic := .duty fun _ c => c.inRestructuring = true ∧ c.licenceWithdrawn = false }

/-- čl. 265 st. 1 tač. 2, st. 4. Conditions: "banka ne može ili vjerovatno neće moći nastaviti
poslovanje, a nisu ispunjeni uslovi za otvaranje stečajnog postupka" (čl. 272 st. 2). Duty:
"Agencija pokreće postupak prinudne likvidacije banke" and "istovremeno … donosi i rješenje o
oduzimanju dozvole za rad banke". -/
def liquidation : Norm Situation Conduct :=
  { source := src "čl. 265 st. 1 tač. 2, st. 4",
    scope := fun s => cannotContinue s = true ∧ ¬ bankruptcyConditions s,
    deontic := .duty fun _ c => c.inCompulsoryLiquidation = true ∧ c.licenceWithdrawn = true }

/-- The other reading: "uslovi za otvaranje stečajnog postupka" as the grounds of čl. 272 st. 2
tač. 1 to 3 only (the reading of the first module). -/
def liquidationGroundsOnly : Norm Situation Conduct :=
  { source := src "čl. 265 st. 1 tač. 2, st. 4",
    scope := fun s => cannotContinue s = true ∧ ¬ bankruptcyGrounds s,
    deontic := .duty fun _ c => c.inCompulsoryLiquidation = true ∧ c.licenceWithdrawn = true }

/-- The witness: an illiquid bank with no short-term public support, solvent, its account not
blocked, no capital case. -/
def witness : Situation :=
  { licenceGrounds := false, assetsBelowLiabilities := false, illiquid := true,
    shortTermSupport := false, extraordinarySupport := false, supportExceptional := false,
    accountBlocked := false, capitalShortfall := false }

/-- An insolvent bank (assets below liabilities): a ground for bankruptcy. -/
def insolvent : Situation :=
  { witness with illiquid := false, assetsBelowLiabilities := true }

/-- A bank that cannot continue because grounds for withdrawing its licence have arisen (say it was
licensed on false documents, čl. 30 st. 1 tač. 1), with no ground for bankruptcy. -/
def licenceCase : Situation :=
  { witness with illiquid := false, licenceGrounds := true }

/-- The two duties can never be honoured together: one keeps the licence, the other withdraws it. -/
theorem clash (s : Situation) : Deontic.Clash restructuring.deontic liquidation.deontic s := by
  intro c ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  rw [h1] at h2
  cases h2

theorem clash_grounds_only (s : Situation) :
    Deontic.Clash restructuring.deontic liquidationGroundsOnly.deontic s := by
  intro c ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  rw [h1] at h2
  cases h2

/-- Where the Agency determines that no other measure would help and that restructuring is in the
public interest, the illiquid bank falls under both articles and the duties collide. -/
theorem collide (h : Determined [noOtherMeasure, publicInterest] witness) :
    Collide restructuring liquidation witness := by
  have hr : restructuringConditions witness :=
    ⟨rfl, h _ (List.Mem.head _), h _ (List.Mem.tail _ (List.Mem.head _))⟩
  refine ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, clash _⟩
  intro ⟨hn, _⟩
  exact hn hr

/-- Wherever the conditions of čl. 231 st. 1 hold, those of čl. 265 st. 1 tač. 2 hold too: the bank
cannot continue, and čl. 272 st. 2 excludes bankruptcy where restructuring is possible. -/
theorem restructuring_within_liquidation (t : Situation) (h : restructuring.scope t) :
    liquidation.scope t :=
  ⟨h.1, fun hb => hb.1 h⟩

/-- With no account blocked, no insolvency, no capital shortfall, and no objective circumstances of
imminent insolvency found, there is no ground for bankruptcy. -/
theorem no_grounds (t : Situation) (h1 : t.accountBlocked = false)
    (h2 : t.assetsBelowLiabilities = false) (h3 : t.capitalShortfall = false)
    (hi : ¬ imminentInsolvency.Holds t) : ¬ bankruptcyGrounds t := by
  intro hg
  rcases hg with hg | hg | hg | ⟨hg, _⟩
  · rw [h1] at hg; cases hg
  · rw [h2] at hg; cases hg
  · exact hi hg
  · rw [h3] at hg; cases hg

/-- The restructuring duty is strictly narrower, given one failing bank whose restructuring the
Agency does not find in the public interest (and that it does not find about to become insolvent). -/
theorem moreSpecific (h : ¬ publicInterest.Holds licenceCase)
    (hi : ¬ imminentInsolvency.Holds licenceCase) :
    MoreSpecific restructuring liquidation :=
  ⟨restructuring_within_liquidation, licenceCase,
    ⟨rfl, fun ⟨_, hg⟩ => no_grounds licenceCase rfl rfl rfl hi hg⟩, fun hr => h hr.2.2⟩

/-- *Lex specialis* within one act: čl. 231 st. 1 prevails over čl. 265 st. 1 tač. 2 and no rule
points the other way. -/
theorem settled (h : ¬ publicInterest.Holds licenceCase)
    (hi : ¬ imminentInsolvency.Holds licenceCase) : Settled restructuring liquidation :=
  settled_specialis_within_act rfl rfl rfl (moreSpecific h hi)
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So, read with čl. 272 st. 2 in full, the collision is no genuine conflict, in any situation. -/
theorem not_genuine (h : ¬ publicInterest.Holds licenceCase)
    (hi : ¬ imminentInsolvency.Holds licenceCase) :
    ¬ GenuineConflict restructuring liquidation :=
  fun ⟨_, hs⟩ => not_genuine_of_settled (Or.inl (settled h hi)) hs

/-- The other reading ("uslovi" = the grounds of čl. 272 st. 2 only): the illiquid bank is under both
norms; the insolvent bank whose restructuring the Agency finds in the public interest is only under
čl. 231 st. 1, the bank of `licenceCase` (no public interest) only under čl. 265 st. 1 tač. 2. Same
act, crossing scopes, no priority clause: a genuine conflict, resting on the Agency's
determinations. -/
theorem conflict_if_grounds_only (h : Determined [noOtherMeasure, publicInterest] witness)
    (hi : Determined [noOtherMeasure, publicInterest] insolvent)
    (hl : ¬ publicInterest.Holds licenceCase)
    (hiw : ¬ imminentInsolvency.Holds witness) (hil : ¬ imminentInsolvency.Holds licenceCase) :
    GenuineConflict restructuring liquidationGroundsOnly := by
  have hr : restructuringConditions witness :=
    ⟨rfl, h _ (List.Mem.head _), h _ (List.Mem.tail _ (List.Mem.head _))⟩
  have hri : restructuringConditions insolvent :=
    ⟨rfl, hi _ (List.Mem.head _), hi _ (List.Mem.tail _ (List.Mem.head _))⟩
  have hab : ¬ MoreSpecific restructuring liquidationGroundsOnly :=
    not_moreSpecific_of (t := insolvent) hri (fun ⟨_, hg⟩ => hg (Or.inr (Or.inl rfl)))
  have hba : ¬ MoreSpecific liquidationGroundsOnly restructuring :=
    not_moreSpecific_of (t := licenceCase) ⟨rfl, no_grounds _ rfl rfl rfl hil⟩ (fun hr => hl hr.2.2)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl hr,
    Norm.applies_of_no_exceptions rfl ⟨rfl, no_grounds _ rfl rfl rfl hiw⟩, clash_grounds_only _⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl hab hba
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0111CrossCheck
