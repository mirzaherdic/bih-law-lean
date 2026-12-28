import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2942: length of the ban on trading in or repairing weapons in Srednjobosanski kanton: six to twelve months, for repeat offenders permanent (SBK weapons law čl. 75 st. 4) vs at most six months for a legal person and one year for a natural person (FBiH Zakon o prekršajima čl. 32 st. 3 and 4)

Formalized in MH-2049, on the shape of BIH-1765 and BIH-1768 (bans on adult education programmes).

**The cantonal law** ("SBK"): Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments leave čl. 75 alone).
* čl. 75 st. 4: 'Za prekršaje iz stava (1) ovoga člana, uz novčanu kaznu, može se izreći i zaštitna mjera zabrana obavljanja djelatnosti prometa,
  popravljanja i prepravljanja oružja ili vođenja civilnog strelišta, u trajanju od šest mjeseci do dvanaest mjeseci, odnosno višestrukom povratniku i
  trajno.'
* St. 1 fines a legal person; st. 3 fines the responsible person and the craftsman 'za prekršaje iz stava (1)'. So st. 4 reaches a craftsman too.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left these articles alone).
* čl. 12 st. 2: 'Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u
  granicama koje određuje ovaj zakon.'
* čl. 32 st. 3 (natural person): 'Zabrana kažnjenoj osobi da obavlja određene poslove može se izreći u trajanju od tri mjeseca do jedne godine …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci …'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The cantonal law allows a ban of ten months on a company; the ZP allows six at most (`conflict`, no open term). For a 'višestruki
povratnik', a term neither law defines, it also allows a permanent ban, which the ZP knows for nobody (`conflict_permanent_legal`,
`conflict_permanent_craftsman`, each on that hypothesis).

**Readings**, as decided for BIH-1765. The ban on trading is the ban on an activity of ZP čl. 28 st. 2 tač. 2, no additional kind of measure (st. 3);
'u periodu do šest mjeseci' covers it and not only the 'druga ograničenja'. On either other reading nothing would collide for a legal person
(`no_conflict_on_other_readings`).

**No clash of duties.** Leaving the ban out, or six months exactly, honours both (`shared_decisions`): the finding is that the canton allows what the
ZP forbids. The words of ZP čl. 32 on when a ban is suitable only narrow the ZP further and are left out.

**Priority.** Two legal orders; no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect in the framework only within one order; a
cantonal law outside the limits stays a finding (`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2942

inductive Offender where
  | legalPerson
  /-- 'obrtnik', a natural person. -/
  | craftsman
  /-- 'odgovorno lice u pravnom licu'. -/
  | responsible
  deriving Repr, DecidableEq

/-- An offender whom the misdemeanour court finds responsible and fines. -/
structure Case where
  offender : Offender
  /-- The offence is one of SBK čl. 75 st. 1. -/
  listed : Bool
  /-- At least 18 (ZP čl. 40 st. 1 does not list čl. 32 for minors). No part for a legal person. -/
  adult : Bool
  /-- Number of earlier final punishments for such offences. -/
  earlier : Nat
  deriving Repr

/-- What the court does about the ban on the activity. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  | permanentBan
  deriving Repr, DecidableEq

/-- No ban, or one of at most `hi` months. -/
def AtMost (hi : Nat) : Decision → Prop
  | .noBan => True
  | .ban m => m ≤ hi
  | .permanentBan => False

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article := "čl. 75 st. 4" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The repeat offender. -/
def repeatOffender : OpenTerm Case :=
  { term := "višestrukom povratniku"
    source := cantonalSource
    decidedBy := "the misdemeanour court"
    why := "neither law says how many earlier punishments, or within what time, make a 'višestruki povratnik'" }

/-- SBK čl. 75 st. 4 (quoted above). Condition: an offence of st. 1, by a legal person, or by a craftsman or responsible person (st. 3). Allowed: no
ban; a ban of six to twelve months; for a repeat offender also a permanent one. The day of publication of 12/14 is not recorded in `corpus/`, so
`enacted` is left 0; between two legal orders it has no effect. -/
def cantonal : Norm Case Decision :=
  { source := cantonalSource
    scope := fun c => c.listed = true
    deontic := .permission fun c d =>
      d = .noBan ∨ (∃ m, d = .ban m ∧ 6 ≤ m ∧ m ≤ 12) ∨ (repeatOffender.Holds c ∧ d = .permanentBan) }

/-- ZP čl. 113 st. 2. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 32 st. 4 with čl. 12 st. 2 (quoted above). Condition: a legal person. Compliant: no ban, or one of at most six months. -/
def limitLegal : Norm Case Decision :=
  { source := federalSource "čl. 32 st. 4"
    enacted := 20140814
    scope := fun c => c.offender = .legalPerson
    overrides := clause
    deontic := .duty fun _ d => AtMost 6 d }

/-- ZP čl. 32 st. 3 with čl. 12 st. 2 (quoted above). Condition: an adult natural person other than the responsible person, for whom st. 2 yields to
the special law. Compliant: no ban, or one of three to twelve months. -/
def limitNatural : Norm Case Decision :=
  { source := federalSource "čl. 32 st. 3"
    enacted := 20140814
    scope := fun c => c.offender = .craftsman ∧ c.adult = true
    overrides := clause
    deontic := .duty fun _ d => AtMost 12 d ∧ ∀ m, d = .ban m → 3 ≤ m }

/-- A company with an approval to trade in weapons does not report a change that matters for the approval in time (čl. 75 st. 1 tač. t, čl. 56). -/
def company : Case := { offender := .legalPerson, listed := true, adult := true, earlier := 0 }

/-- The same company after five earlier punishments. -/
def repeatCompany : Case := { company with earlier := 5 }

/-- A craftsman after five earlier punishments. -/
def repeatCraftsman : Case := { repeatCompany with offender := .craftsman }

/-- The witness in words: a company that trades in weapons does not report a change that matters for its approval in time. SBK čl. 75 st. 4 lets the
court ban it from trading for ten months; ZP čl. 32 st. 4 allows six at most. -/
theorem conflict : GenuineConflict cantonal limitLegal :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .ban 10, Or.inr (Or.inl ⟨10, rfl, by decide, by decide⟩), (by decide : ¬ 10 ≤ 6)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- If the court holds the company to be a repeat offender, the canton allows a permanent ban, the ZP none. -/
theorem conflict_permanent_legal (h : Determined [repeatOffender] repeatCompany) : GenuineConflict cantonal limitLegal :=
  ⟨repeatCompany,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .permanentBan, Or.inr (Or.inr ⟨h _ (List.Mem.head _), rfl⟩), id⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a craftsman, whom ZP čl. 32 st. 3 lets the court ban for a year at most. -/
theorem conflict_permanent_craftsman (h : Determined [repeatOffender] repeatCraftsman) : GenuineConflict cantonal limitNatural :=
  ⟨repeatCraftsman,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .permanentBan, Or.inr (Or.inr ⟨h _ (List.Mem.head _), rfl⟩), fun h => h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- For a legal person the ranges meet at no ban and at six months only. -/
theorem shared_decisions (m : Nat) : (6 ≤ m ∧ m ≤ 12) ∧ AtMost 6 (.ban m) ↔ m = 6 := by
  show (6 ≤ m ∧ m ≤ 12) ∧ m ≤ 6 ↔ m = 6
  omega

/-- For a craftsman who is no repeat offender every cantonal ban is within the federal limit. -/
theorem no_clash_for_first_craftsman (m : Nat) (h : 6 ≤ m ∧ m ≤ 12) : AtMost 12 (.ban m) ∧ 3 ≤ m :=
  ⟨h.2, Nat.le_trans (by decide) h.1⟩

/-- The two questions on the federal text, as in BIH-1765. -/
structure Reading where
  /-- The ban is the listed measure of ZP čl. 28 st. 2 tač. 2, not an additional kind (st. 3). -/
  listedKind : Bool
  /-- 'u periodu do šest mjeseci' covers the ban on the activity, not only the other restrictions. -/
  limitCoversBan : Bool

def limitUnder (r : Reading) : Norm Case Decision :=
  { limitLegal with scope := fun c => c.offender = .legalPerson ∧ r.listedKind = true ∧ r.limitCoversBan = true }

/-- On either reading not taken nothing would collide. -/
theorem no_conflict_on_other_readings (r : Reading) (hr : r.listedKind = false ∨ r.limitCoversBan = false) (n : Norm Case Decision) :
    ¬ GenuineConflict n (limitUnder r) := by
  intro ⟨_, h, _⟩
  have hs := h.2.1.1
  cases hr with
  | inl e => exact Bool.false_ne_true (e.symm.trans hs.2.1)
  | inr e => exact Bool.false_ne_true (e.symm.trans hs.2.2)

end BihLaw.Findings.Bih2942
