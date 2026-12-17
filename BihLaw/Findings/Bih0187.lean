import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0187 (rejected): an invalidity pension after an injury at work with under 15 years of staž osiguranja, determined for 15 years (FBiH ZPIO čl. 61) or for 40 years (čl. 62)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 58, 60, 61 and 62 are the 13/18 text,
changed by none of the amending laws. In force on 1 March 2018 (čl. 153). Formalized in MH-454.

The norms. Čl. 61, headed '(Najniži iznos invalidske penzije)': 'Osiguraniku koji ima manje od 15 godina staža
osiguranja invalidska penzija se određuje za staž osiguranja od 15 godina, koja ne može biti manja od iznosa najniže
penzije određene u skladu sa ovim zakonom.' Čl. 62, headed '(Invalidska penzija u slučaju povrede na radu ili
profesionalne bolesti)': 'Osiguraniku kod koga je invalidnost prouzrokovana povredom na radu ili profesionalnom bolešću
invalidska penzija se određuje za staž osiguranja od 40 godina.' After an injury at work the right needs no staž
(čl. 58 st. 1 tač. a); the amount is computed as for an old-age pension (čl. 60; čl. 44 st. 2: personal coefficient
times staž osiguranja).

Why the candidate is rejected. Read alone, 'se određuje za staž osiguranja od 15 godina' fixes a figure, and for a
worker with a short career injured at work it collides with the 40 years of čl. 62 (`literal_collides`). But the act
heads čl. 61 'Najniži iznos invalidske penzije', the lowest amount of an invalidity pension: the heading is part of
the enacted text, and it says what the article is for, a minimum below which an invalidity pension of a short career
does not fall. The article's own second clause ('koja ne može biti manja od iznosa najniže penzije') is a floor of the
same kind. Read so, čl. 61 requires a pension for at least 15 years, and the pension for 40 years that čl. 62 requires
honours both (`compatible`, `no_genuine`). The FBiH act thus settles, by its own words, the question the RS twin
(BIH-0195, RS čl. 62 and 63, no headings) leaves open.

Modelling choices.
* Situation: an insured person with a right to an invalidity pension (čl. 58), his staž osiguranja in whole months,
  and whether the invalidity was caused by an injury at work or an occupational disease (mixed causes, čl. 63, left
  out for both norms alike).
* Conduct: the staž osiguranja, in months, for which the insurer determines the pension. The floor of the lowest
  pension (čl. 61 second clause, čl. 81) is on the amount, not the staž, and is left out: it changes nothing here.
-/

namespace BihLaw.Findings.Bih0187

/-- An insured person whose invalidity pension the insurer determines. -/
structure Case where
  /-- The person has the right to an invalidity pension (čl. 58). -/
  entitled : Bool
  /-- Staž osiguranja completed, in whole months. -/
  insuranceMonths : Nat
  /-- The invalidity was caused by an injury at work or an occupational disease (čl. 58 st. 1 tač. a, čl. 62). -/
  workCause : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- How čl. 61 is read: as fixing the staž of the computation, or, with its heading, as a minimum. -/
inductive Reading where
  /-- 'se određuje za staž osiguranja od 15 godina', alone: exactly 15 years. -/
  | literal
  /-- With the heading '(Najniži iznos invalidske penzije)': at least 15 years. -/
  | minimum
  deriving Repr, DecidableEq

/-- What čl. 61 requires of the staž of the computation, on a reading. -/
def requires61 : Reading → Nat → Prop
  | .literal, m => m = 180
  | .minimum, m => 180 ≤ m

/-- čl. 61 '(Najniži iznos invalidske penzije)': "Osiguraniku koji ima manje od 15 godina staža osiguranja invalidska
penzija se određuje za staž osiguranja od 15 godina, …".

Conditions encoded: a right to an invalidity pension; less than 15 years (180 months) of staž osiguranja. Compliant:
the pension is determined for 15 years (literal) or for at least 15 years (with the heading). -/
def lowest (r : Reading) : Norm Case Nat :=
  { source := src "čl. 61"
    enacted := 20180301
    scope := fun c => c.entitled = true ∧ c.insuranceMonths < 180
    deontic := .duty fun _ m => requires61 r m }

/-- čl. 62: "Osiguraniku kod koga je invalidnost prouzrokovana povredom na radu ili profesionalnom bolešću invalidska
penzija se određuje za staž osiguranja od 40 godina."

Conditions encoded: a right to an invalidity pension; invalidity caused by an injury at work or an occupational
disease. Compliant: the pension is determined for 40 years (480 months). -/
def workInjury : Norm Case Nat :=
  { source := src "čl. 62"
    enacted := 20180301
    scope := fun c => c.entitled = true ∧ c.workCause = true
    deontic := .duty fun _ m => m = 480 }

/-- An employee aged 27 with six years (72 months) of staž osiguranja, disabled (I. kategorija) by an accident at work. -/
def witness : Case := { entitled := true, insuranceMonths := 72, workCause := true }

/-- Read without its heading, čl. 61 collides with čl. 62 on the witness. -/
theorem literal_collides : Collide (lowest .literal) workInjury witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun m ⟨h₁, h₂⟩ => by
      have h₁' : m = 180 := h₁
      rw [h₁'] at h₂; exact absurd h₂ (by decide)⟩

/-- Read with its heading as a minimum, čl. 61 never collides with čl. 62: a pension for 40 years honours both. -/
theorem compatible (c : Case) : ¬ Collide (lowest .minimum) workInjury c :=
  fun ⟨_, _, h⟩ => h 480 ⟨show 180 ≤ 480 by decide, rfl⟩

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (c : Case) : ¬ GenuineConflictAt (lowest .minimum) workInjury c :=
  fun h => compatible c h.1

end BihLaw.Findings.Bih0187
