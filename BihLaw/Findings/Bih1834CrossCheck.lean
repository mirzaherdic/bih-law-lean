import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1834, cross-check (MH-1697): a regulation due almost six years before the duty to adopt it

Second formalization, written without reading `BihLaw.Findings.Bih1834` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1697, the act in `corpus/fbih/` and the text of the amending law
44/11 (the Government's register, the act's `source_urls`).

Zakon o policijskim službenicima FBiH (27/05, 70/08, 44/11, 13/18):

* čl. 131 st. 1: "U roku od tri mjeseca od stupanja na snagu ovog Zakona ministar će donijeti propise o: - posebnim
  policijskim uniformama i dopunskim dijelovima policijske uniforme za obavljanje poslova i zadataka u specifičnim
  geografskim i klimatskim uvjetima za policijske službenike zaposlene u policijskom organu. …" The lead-in is of 27/05;
  44/11 čl. 8 added only the indent ("U članu 131. dodaje se nova alineja jedan koja glasi: …").
* čl. 5 st. 5, added by 44/11 čl. 1: "Federalni ministar unutrašnjih poslova propisat će posebne policijske uniforme …
  kao i dopunske dijelove policijske uniforme …".
* čl. 137: "Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u "Službenim novinama Federacije Bosne i
  Hercegovine"." 44/11 čl. 9 says the same of 44/11, which sets no other time limit for the regulation.

**Dates** (`meta.json`): 27/05 published on 4 May 2005, 44/11 on 20 July 2011; each in force the next day. The proof holds
for every way of counting the three months that ends them before 21 July 2011 (`impossible_of_periodEnd`).

**Reading.** The indent became part of čl. 131, whose 'ovog Zakona' is the act: its own entry into force (čl. 137). If the
words meant the entry into force of 44/11 for the new indent, the duty could be met until 21 October 2011
(`amending_law_reading_meetable`); that is probably what was meant, but 44/11 did not write it, though its čl. 7 wrote a
running period ('u roku od 30 dana od dana stupanja na snagu ovog zakona') into čl. 128a. The finding rests on the text as
written. Čl. 5 st. 5 by itself has no time limit: only the time limit of čl. 131 is impossible.
-/

namespace BihLaw.Findings.Bih1834CrossCheck

open BihLaw

/-- 27/05 in force: the day after its publication on 4 May 2005 (čl. 137). -/
def actInForce : Date := (⟨2005, 5, 4⟩ : Date).addDays 1

/-- 44/11 in force, and with it čl. 5 st. 5 and the indent: the day after its publication on 20 July 2011. -/
def dutyStart : Date := (⟨2011, 7, 20⟩ : Date).addDays 1

theorem dates : actInForce = ⟨2005, 5, 5⟩ ∧ dutyStart = ⟨2011, 7, 21⟩ := by decide

/-- Three months from 5 May 2005. -/
def periodEnd : Date := ⟨2005, 8, 5⟩

/-- An authority the act charges with adopting regulations (čl. 130, 131, 132). -/
inductive Authority where
  | government
  | minister
  | headOfPolice
  deriving Repr, DecidableEq

/-- The subject of a regulation: the first indent of čl. 131 st. 1, or another matter. -/
inductive Matter where
  | specialUniforms
  | other
  deriving Repr, DecidableEq

/-- An authority with a regulation to adopt, on a day the act is applied. -/
structure Situation where
  authority : Authority
  matter : Matter
  /-- the day on which the act is applied: the indent is part of it only from `dutyStart` -/
  day : Date
  /-- a regulation on this matter is already in force when the indent joins the act -/
  alreadyRegulated : Bool
  deriving Repr, DecidableEq

/-- The day the regulation is adopted. -/
structure Conduct where
  adopted : Date
  deriving Repr, DecidableEq

/-- Complying when the period ends on `p`: the matter is already regulated, or the minister adopts the regulation within
the period; an adoption that fulfils this duty is one made since the duty and its basis, čl. 5 st. 5, exist. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.alreadyRegulated = true ∨ (dutyStart ≤ c.adopted ∧ c.adopted ≤ p)

/-- Čl. 131 st. 1, first indent, with čl. 5 st. 5, the period ending on `p`. Conditions: the federal minister of internal
affairs; the special police uniforms and additional parts; the indent in force. -/
def uniformsDutyBy (p : Date) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18"
        article := "čl. 131 st. 1" }
    enacted := 20110721
    scope := fun s => s.authority = .minister ∧ s.matter = .specialUniforms ∧ dutyStart ≤ s.day
    deontic := .duty (CompliantBy p) }

/-- The duty as written: three months from the act's entry into force. -/
def uniformsDuty : Norm Situation Conduct := uniformsDutyBy periodEnd

/-- The minister on 21 July 2011, with no regulation on special police uniforms. -/
def witness : Situation :=
  { authority := .minister, matter := .specialUniforms, day := dutyStart, alreadyRegulated := false }

/-- Every case without an earlier regulation, for any count of the period that ends before 21 July 2011. -/
theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation) (hs : (uniformsDutyBy p).scope s)
    (hn : s.alreadyRegulated = false) : ImpossibleDutyAt (uniformsDutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, fun c hc => ?_⟩
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · exact absurd (Nat.lt_of_le_of_lt (Nat.le_trans h1 h2) hp) (Nat.lt_irrefl _)

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (uniformsDutyBy p) :=
  ⟨witness, impossibleAt hp witness ⟨rfl, rfl, Nat.le_refl _⟩ rfl⟩

/-- **The impossible duty.** The minister must adopt the regulation by 5 August 2005 under a provision that exists since
21 July 2011. -/
theorem defect : ImpossibleDuty uniformsDuty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: three months from the entry into force of 44/11, to 21 October 2011. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (uniformsDutyBy ⟨2011, 10, 21⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2011, 10, 21⟩) rfl
    fun _ _ => ⟨⟨dutyStart⟩, Or.inr ⟨Nat.le_refl _, by decide⟩⟩

end BihLaw.Findings.Bih1834CrossCheck
