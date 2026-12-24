import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1689: driving licence of a holder over 55 with a health limit, never shorter than three years (čl. 186 st. 6) vs down to two years (čl. 186 st. 7)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* St. 3: ten years, 'a licima starijim od 65 godina … tri godine'. St. 6: 'Licima koja u vrijeme izdavanja vozačke dozvole imaju više od 55 godina izdaje se
  vozačka dozvola čiji ji rok važenja do navršenih 65 godina, s tim da taj rok ne može biti kraći od tri godine.' St. 7: 'Izuzetno od odredbe stava (3),
  vozačka dozvola može se izdati ili se njeno važenje može ograničiti i na rokove kraće od utvrđenih na osnovu nalaza i mišljenja zdravstvene ustanove …,
  ali ne na rok kraći od dvije godine.'
* **The finding rests on a reading: the exception of st. 7 is taken as written.** It is an exception to st. 3 and does not name st. 6, so the floor of
  st. 6 stands, while st. 7 lets the authority limit any licence. The reference is no leftover: 6/06 already had both paragraphs, one after
  the other, with this wording; 44/07 only renumbered them.
* Two other readings leave no collision, and the text excludes neither: st. 7 as an exception to st. 6 too (`no_collision_if_exception`; for it: the
  minimum of st. 6 completes the count to the age of 65, and a holder over 65 may be limited to two years), or st. 7 as confined to
  licences whose term st. 3 sets (`no_collision_if_only_st3`).
* Only the floor of st. 6 is modelled, not the rule that the term runs to the age of 65. St. 6 has no use after 65 (st. 3 then sets three years), so
  its scope ends there.
* Ages and terms in months.
-/

namespace BihLaw.Findings.Bih1689

open BihLaw

/-- An applicant for a driving licence. -/
structure Case where
  /-- The age on the day of issue, in months. -/
  ageMonths : Nat
  /-- The health certificate supports only a term shorter than the one laid down (st. 7). -/
  healthLimit : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 186 st. 6 (quoted above). Conditions encoded: over 55 and not over 65 on the day of issue. Compliant: a term of at least three years. -/
def floor55 : Norm Case Nat :=
  { source := src "čl. 186 st. 6"
    scope := fun s => 55 * 12 < s.ageMonths ∧ s.ageMonths ≤ 65 * 12
    deontic := .duty fun _ term => 36 ≤ term }

/-- Čl. 186 st. 7 (quoted above). Conditions encoded: a finding of the health institution that supports a shorter term, at any age. Allowed: a term
of two years or more. -/
def health : Norm Case Nat :=
  { source := src "čl. 186 st. 7"
    scope := fun s => s.healthLimit = true
    deontic := .permission fun _ term => 24 ≤ term }

/-- An applicant aged 58 whose certificate supports two years. -/
def witness : Case := { ageMonths := 696, healthLimit := true }

/-- The witness in words: a driver aged 58 renews the licence with a certificate that supports driving for two years only. St. 7 lets the authority
issue it for two years; st. 6 says that the term cannot be shorter than three. One act, no clause that orders these two paragraphs, and each has
cases the other lacks (a healthy driver of 58; a driver of 40 with a health limit). -/
theorem conflict : GenuineConflict health floor55 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
      24, Nat.le_refl 24, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with ageMonths := 480 }) rfl (fun h => absurd h.1 (by decide)))
      (not_moreSpecific_of (t := { witness with healthLimit := false }) ⟨by decide, by decide⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Readings not taken -/

/-- St. 6 with st. 7 as an exception to it. -/
def floor55Excepted : Norm Case Nat :=
  { floor55 with exceptions := [{ source := src "čl. 186 st. 7", holds := fun s => s.healthLimit = true }] }

/-- Then two years stand and nothing collides. -/
theorem no_collision_if_exception (s : Case) : ¬ Collide health floor55Excepted s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self _ _) ha.1

/-- St. 7 confined to licences whose term st. 3 sets. -/
def healthOnlySt3 : Norm Case Nat :=
  { health with scope := fun s => s.healthLimit = true ∧ ¬ floor55.scope s }

/-- Then three years stand and nothing collides. -/
theorem no_collision_if_only_st3 (s : Case) : ¬ Collide healthOnlySt3 floor55 s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

end BihLaw.Findings.Bih1689
