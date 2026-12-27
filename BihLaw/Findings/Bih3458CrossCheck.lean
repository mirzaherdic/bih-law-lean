import BihLaw.Findings.Bih3425CrossCheck

/-!
# BIH-3458, cross-check (MH-2513)

Second formalization, made from the claim and the articles alone.

Županija Zapadnohercegovačka: a person against whom an indictment is confirmed, for any offence, cannot be employed in a
primary school (čl. 74 st. 2 tač. f) or a secondary school (čl. 83 st. 2 tač. f). FBiH Zakon o krivičnom postupku čl. 19: for
offences of up to five years the consequences of proceedings begin with the convicting judgment.

The situations and the norm of čl. 19 are those of the cross-check of BIH-3425.
-/

namespace BihLaw.Findings.Bih3458CrossCheck

open BihLaw.Findings.Bih3425CrossCheck

/-- Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2: "Da bi određena osoba mogla zasnovati radni odnos u osnovnoj školi
mora ispunjavati sljedeće opće uvjete: … f) da protiv nje nije potvrđena optužnica za kazneno djelo". Conditions: a post in a
primary school of the canton and a confirmed indictment for any offence. The point itself fixes the stage. Tač. g has its own
rule for final convictions, tač. h for an indictment only filed for abuse of a child. -/
def primary : Norm Case Decision :=
  bar { jurisdiction := .canton "Zapadnohercegovački"
        rank := .law
        act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
        gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
        article := "čl. 74 st. 2 tač. f" }
    fun s => s.canton = "Zapadnohercegovački" ∧ s.aim = .primarySchoolPost ∧ s.indictmentConfirmed = true

/-- Zakon o odgoju i obrazovanju u srednjoj školi čl. 83 st. 2: "Da bi određena osoba mogla zasnovati radni odnos u srednjoj školi
mora ispunjavati sljedeće opće uvjete: … f) da protiv nje nije potvrđena optužnica za kazneno djelo". -/
def secondary : Norm Case Decision :=
  bar { jurisdiction := .canton "Zapadnohercegovački"
        rank := .law
        act := "Zakon o odgoju i obrazovanju u srednjoj školi"
        gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
        article := "čl. 83 st. 2 tač. f" }
    fun s => s.canton = "Zapadnohercegovački" ∧ s.aim = .secondarySchoolPost ∧ s.indictmentConfirmed = true

/-- Witness: an applicant for a post in a primary school with a confirmed indictment for an offence of up to three years, no
judgment, and nothing else against them. Čl. 74 keeps them out from the confirmation; čl. 19 names the same stage only for
graver offences and puts the consequence for this one off to the convicting judgment. Two legal orders, no clause of priority. -/
theorem conflict : GenuineConflict primary procedural :=
  genuine_of _ _ _ (chargedPerson "Zapadnohercegovački" .primarySchoolPost) rfl ⟨rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- The same for a post in a secondary school. -/
theorem conflict_secondary : GenuineConflict secondary procedural :=
  genuine_of _ _ _ (chargedPerson "Zapadnohercegovački" .secondarySchoolPost) rfl ⟨rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- Control: for an offence punishable by more than five years nothing collides, since both laws wait for the confirmed
indictment. -/
theorem no_collision_graver {s : Case} (h : ¬ s.Lighter) :
    ¬ Collide primary procedural s ∧ ¬ Collide secondary procedural s :=
  ⟨fun hc => no_collision_once_begun _ (Or.inr ⟨h, hc.1.1.2.2⟩) hc,
   fun hc => no_collision_once_begun _ (Or.inr ⟨h, hc.1.1.2.2⟩) hc⟩

/-- Why čl. 19 cannot be read as merely supplying the first day here: a bar that starts at the confirmed indictment for an
offence of up to five years is what the point says, and on that reading it would not apply to such a person at all before the
judgment, though the indictment is confirmed. -/
theorem timing_reading_empties_the_point :
    primary.applies (chargedPerson "Zapadnohercegovački" .primarySchoolPost) ∧
      ¬ (timed primary).applies (chargedPerson "Zapadnohercegovački" .primarySchoolPost) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
   fun h => h.2 _ (List.mem_singleton.2 rfl) (procedural_applies _ _)⟩


end BihLaw.Findings.Bih3458CrossCheck
