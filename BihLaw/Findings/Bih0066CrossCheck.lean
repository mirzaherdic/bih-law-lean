import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0066, cross-check (MH-284)

Second formalization, written without reading `BihLaw.Findings.Bih0066` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine/`.

**The law.** Zakon o radu Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
12/25, official consolidated text of 34/19, 2/21, 6/21, 15/22):

* čl. 76 st. 1: "Poslodavac ne smije tražiti bilo kakve podatke o trudnoći, ne može odbiti da zaposli
  ženu zbog trudnoće, niti joj može otkazati ugovor o radu tokom trudnoće, trudničkog bolovanja ili
  korištenja porodiljskog odsustva."
* čl. 76 st. 2: "Prestanak ugovora o radu na određeno vrijeme ne smatra se otkazom ugovora o radu u
  skladu sa stavom 1 ovog člana."
* čl. 113 st. 1: "Poslodavac može bez otkaznog roka otkazati ugovor o radu radniku u slučaju da je
  radnik odgovoran za težu povredu radnih obaveza iz ugovora o radu, a koji su takve prirode da ne bi
  bilo osnovano očekivati od poslodavca da nastavi radni odnos."
* čl. 114: "Težom povredom iz člana 113 stava 1 ovog zakona smatra se: … b) krađa, namjerno
  uništenje, oštećenje ili nezakonito raspolaganje sredstvima poslodavca, …"
* čl. 118 st. 1: such a dismissal "u roku od trideset (30) dana od dana saznanja za činjenicu zbog
  koje se daje otkaz, ali najduže u roku od jedne godine od dana učinjene povrede".
* čl. 119: before a dismissal for conduct the employer must let the worker answer the charges.
* čl. 85 st. 1: a worker on sick leave after an injury at work cannot be dismissed "osim ako je
  počinio težu povredu radne obaveze, usljed koje je došlo do povrede".
* čl. 1: the law governs "ako posebnim zakonom nije drugačije određeno".

**The collision.** A pregnant worker employed for an indefinite term steals the employer's property
(čl. 114 tač. b). The employer learns of it, hears her (čl. 119) and, within 30 days, finds (the open
term) that continuing the employment cannot reasonably be expected. Čl. 113 st. 1 allows dismissal
without notice; čl. 76 st. 1 forbids dismissing her "tokom trudnoće". Two provisions of one act with
no priority clause whose conditions overlap without either containing the other: no rule settles
it (`conflict`).

**Readings.**

* Čl. 76 st. 1 is temporal ("tokom trudnoće"): any dismissal during pregnancy, pregnancy sick leave
  or maternity leave, not only one *because of* pregnancy (that is the separate "ne može odbiti da
  zaposli ženu zbog trudnoće", and čl. 116 tač. b). The law writes a misconduct exception where it
  wants one: čl. 85 st. 1 and st. 2 ("osim ako je počinio težu povredu radne obaveze"); čl. 76 has
  none. Its only carve-out, st. 2 (expiry of a fixed-term contract), is not in play for an
  indefinite-term contract and is not modelled.
* "teža povreda" is closed by čl. 114 for the witness (tač. b, theft), so it is a fact
  (`listedInArt114`); tač. j ("svako drugo ponašanje …") would be open and is not used.
* "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos" is read as a
  further condition and an open term (`seriousNature`), a property of the breach, determined by the
  employer under review by the court.
* The deadline (čl. 118 st. 1) and the hearing (čl. 119) are encoded as conditions of the permission.
  The written, reasoned decision (čl. 115) is a matter of form, not modelled.
* Čl. 1 ("ako posebnim zakonom nije drugačije određeno") is an exception to both norms alike.
-/

namespace BihLaw.Findings.Bih0066CrossCheck

open BihLaw

/-- The worker's breach of duty. -/
structure Breach where
  /-- the worker is responsible for it -/
  responsible : Bool
  /-- it is one of the serious breaches listed in čl. 114 tač. a–i -/
  listedInArt114 : Bool
  deriving Repr, DecidableEq

/-- A worker the employer considers dismissing. -/
structure Situation where
  /-- a "radnik" of a "poslodavac" (čl. 2 tač. a, b) -/
  employed : Bool
  pregnant : Bool
  onPregnancySickLeave : Bool
  onMaternityLeave : Bool
  breach : Breach
  /-- within 30 days of learning the fact and one year of the breach (čl. 118 st. 1) -/
  withinDeadline : Bool
  /-- the worker was allowed to answer the charges (čl. 119) -/
  defenceHeard : Bool
  /-- a special law provides otherwise (čl. 1) -/
  specialLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the employer does with the contract. -/
inductive Act where
  | keep
  | dismissWithNotice
  | dismissWithoutNotice
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- čl. 113 st. 1: "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni
odnos". -/
def seriousNature : OpenTerm Breach :=
  { term := "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos",
    source := src "čl. 113 st. 1",
    decidedBy := "the employer deciding on the dismissal, under review by the court",
    why := "the law gives no criteria for when continuing the employment cannot reasonably be expected" }

/-- čl. 1: "ako posebnim zakonom nije drugačije određeno". -/
def specialLaw : Exception Situation :=
  { source := src "čl. 1", holds := fun s => s.specialLawOtherwise = true }

/-- čl. 76 st. 1. Conditions: a worker who is pregnant, on pregnancy sick leave ("trudničkog
bolovanja") or using maternity leave ("korištenja porodiljskog odsustva"). Duty: the employer may
not "otkazati ugovor o radu" (any dismissal). -/
def noDismissal : Norm Situation Act :=
  { source := src "čl. 76 st. 1",
    scope := fun s => s.employed = true ∧
      (s.pregnant = true ∨ s.onPregnancySickLeave = true ∨ s.onMaternityLeave = true),
    exceptions := [specialLaw],
    deontic := .duty fun _ c => c = .keep }

/-- čl. 113 st. 1 with čl. 114, čl. 118 st. 1 and čl. 119. Conditions: the worker "odgovoran za težu
povredu radnih obaveza" (a breach of čl. 114), of a nature that continuing the employment "ne bi bilo
osnovano očekivati" (open term), within the deadline, the worker heard. Permission: dismissal "bez
otkaznog roka". -/
def summaryDismissal : Norm Situation Act :=
  { source := src "čl. 113 st. 1",
    scope := fun s => s.employed = true ∧ s.breach.responsible = true ∧
      s.breach.listedInArt114 = true ∧ seriousNature.Holds s.breach ∧
      s.withinDeadline = true ∧ s.defenceHeard = true,
    exceptions := [specialLaw],
    deontic := .permission fun _ c => c = .dismissWithoutNotice }

/-- The breach of the witness: theft of the employer's property (čl. 114 tač. b), for which she is
responsible. -/
def theBreach : Breach := { responsible := true, listedInArt114 := true }

/-- The witness: a pregnant worker, responsible for theft, heard and dismissed within the deadline;
no special law provides otherwise. -/
def witness : Situation :=
  { employed := true, pregnant := true, onPregnancySickLeave := false, onMaternityLeave := false,
    breach := theBreach, withinDeadline := true, defenceHeard := true, specialLawOtherwise := false }

/-- The same worker, not pregnant: only čl. 113 governs. -/
def notProtected : Situation := { witness with pregnant := false }

/-- A pregnant worker with no breach: only čl. 76 governs. -/
def noBreach : Situation :=
  { witness with breach := { responsible := false, listedInArt114 := false } }

theorem collide (h : Determined [seriousNature] theBreach) :
    Collide summaryDismissal noDismissal witness := by
  have hs : seriousNature.Holds theBreach := h seriousNature (List.Mem.head _)
  refine ⟨⟨⟨rfl, rfl, rfl, hs, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, .dismissWithoutNotice, rfl, ?_⟩
  · intro e he
    simp [summaryDismissal] at he
    subst he
    simp [specialLaw, witness]
  · intro e he
    simp [noDismissal] at he
    subst he
    simp [specialLaw, witness]
  · show ¬ (Act.dismissWithoutNotice = Act.keep)
    decide

/-- Neither norm's conditions contain the other's. -/
theorem neither_more_specific (h : Determined [seriousNature] theBreach) :
    ¬ MoreSpecific noDismissal summaryDismissal ∧ ¬ MoreSpecific summaryDismissal noDismissal := by
  have hs : seriousNature.Holds theBreach := h seriousNature (List.Mem.head _)
  constructor
  · intro ⟨hsub, _⟩
    have := hsub noBreach ⟨rfl, Or.inl rfl⟩
    exact absurd this.2.1 (by decide)
  · intro ⟨hsub, _⟩
    have := hsub notProtected ⟨rfl, rfl, rfl, hs, rfl, rfl⟩
    rcases this.2 with h1 | h1 | h1 <;> exact absurd h1 (by decide)

/-- No rule settles one of two provisions of this act over the other when neither is more
specific. -/
theorem unsettled_of_incomparable {a b : Norm Situation Act}
    (hord : SameOrder a b) (hact : a.source.act = b.source.act)
    (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ s, ¬ a.yields s) (hyb : ∀ s, ¬ b.yields s)
    (hoa : ∀ s, ¬ a.overrides s) (hob : ∀ s, ¬ b.overrides s) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm Situation Act}, SameOrder x y → x.source.act = y.source.act →
      ¬ MoreSpecific x y → (∀ s, ¬ x.overrides s) → (∀ s, ¬ y.yields s) → ¬ Settled x y := by
    intro x y _ hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hord hact hab hoa hyb, key (Eq.symm hord) (Eq.symm hact) hba hob hya⟩

/-- A pregnant worker responsible for theft of the employer's property, heard and dismissed within
30 days: if the employer (under the court's review) determines that the theft makes continuing the
employment unreasonable, čl. 113 st. 1 allows dismissal without notice, while čl. 76 st. 1 forbids
dismissing her during pregnancy. No priority rule decides between the two provisions of one act. -/
theorem conflict (h : Determined [seriousNature] theBreach) :
    GenuineConflict summaryDismissal noDismissal :=
  ⟨witness, collide h,
    unsettled_of_incomparable rfl rfl (neither_more_specific h).2 (neither_more_specific h).1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0066CrossCheck
