import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3236: values of the pay coefficients and the amounts of the allowances of BPK police officers: by a special law (BPK Zakon o policijskim službenicima čl. 107 st. 1) vs set by the Government's decree itself (Uredba čl. 8, 17 st. 2)

Formalized in MH-1819.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 –
ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 107 st. 1: 'Posebnim zakonom utvrđuje se vrijednost koeficijenata za platne razrede iz člana 97. ovog Zakona, te kriteriji, uvjeti i
  iznosi naknada iz članova 103. i 106. ovog Zakona.'
* čl. 97 st. 3: the value 'utvrđuje nadležni organ propisom iz člana 107'. čl. 106 st. 1 tač. a: the allowance 'za troškove prijevoza na
  posao i sa posla'.
* čl. 141 tač. f: the Government adopts a decree on 'plaćama, naknadama i platnoj listi (član 107)'. It does not say that the decree sets
  the values or the amounts; read so, it leaves čl. 107 st. 1 whole (`BihLaw.Findings.Bih2411.compatible`).

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23;
"Uredba"), adopted under ZPS čl. 141 tač. f:
* čl. 8: 'Vrijednost koeficijenta za obračun plaće policijskog službenika utvrđuje se prema platnom razredu koji je vezan za čin i to: …',
  with a value for each of the ten grades (6,95 to 2,70).
* čl. 17 st. 2: 'Naknada za prevoz utvrđuje se u visini od 50% cijene mjesečne karte …'.

Modelling choices.
* Situation: one of the two matters of čl. 107 st. 1 is to be laid down for the police officers of the canton.
* Conduct: the kind of act by which it is laid down. A decree is no 'zakon'; the ZPS itself keeps 'zakon' (čl. 107) and 'uredba' (čl. 141)
  apart.
* The Uredba lays the matters down itself: it does not refer to a special law for them.
* The ZPS has no exception for the time until the special law is adopted; čl. 146 st. (1) keeps only the older bylaws, for a time.
* A bylaw against the law it implements: *lex superior* points to the law and does not settle (`unsettled_of_rank_ne`, `law_prevails`).
-/

namespace BihLaw.Findings.Bih3236

open BihLaw

/-- The matters of ZPS čl. 107 st. 1. -/
inductive Matter where
  /-- 'vrijednost koeficijenata za platne razrede iz člana 97.' -/
  | coefficientValues
  /-- criteria, conditions and amount of the allowance for travel to and from work (čl. 106 st. 1 tač. a) -/
  | travelAllowance
  /-- those of the other allowances of čl. 103 and 106 -/
  | otherAllowances
  deriving DecidableEq, Repr

/-- The kinds of act by which a matter can be laid down. -/
inductive Instrument where
  /-- 'poseban zakon', adopted by the cantonal Assembly -/
  | specialLaw
  /-- 'uredba' of the cantonal Government -/
  | decree
  deriving DecidableEq, Repr

/-- ZPS čl. 107 st. 1 (quoted above): the matter is laid down by a special law.

Conditions: one of the matters the paragraph lists (the situation type). -/
def law : Norm Matter Instrument :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
                article := "čl. 107 st. 1" }
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun _ i => i = .specialLaw }

def uredbaSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article }

/-- Uredba čl. 8 (quoted above): the values of the coefficients are those the decree lays down.

Condition encoded: the matter is the value of the coefficients. -/
def decreeCoefficients : Norm Matter Instrument :=
  { source := uredbaSource "čl. 8"
    enacted := 20220716
    scope := fun m => m = .coefficientValues
    deontic := .duty fun _ i => i = .decree }

/-- Uredba čl. 17 st. 2 (quoted above): the amount of the travel allowance is the one the decree lays down.

Condition encoded: the matter is the travel allowance. -/
def decreeTravel : Norm Matter Instrument :=
  { source := uredbaSource "čl. 17 st. 2"
    enacted := 20220716
    scope := fun m => m = .travelAllowance
    deontic := .duty fun _ i => i = .decree }

/-- A matter cannot be laid down by a special law and by the decree: the two orders clash. -/
theorem clash (m : Matter) :
    Deontic.Clash (S := Matter) (.duty fun _ i => i = Instrument.specialLaw) (.duty fun _ i => i = Instrument.decree) m := by
  intro i ⟨h₁, h₂⟩
  have e : Instrument.specialLaw = Instrument.decree := Eq.trans (Eq.symm h₁) h₂
  cases e

/-- The values of the coefficients of the ten pay grades: ZPS čl. 107 st. 1 has them set by a special law, Uredba čl. 8 sets them itself.
The two acts are of different rank and neither gives way by its own words. -/
theorem conflict : GenuineConflict law decreeCoefficients :=
  ⟨.coefficientValues, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, clash _⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the travel allowance of čl. 106 st. 1 tač. a, whose amount Uredba čl. 17 st. 2 sets.Not part of what is certified (MH-2218): FBiH
Zakon o plaćama i naknadama policijskih službenika (45/10) čl. 34 has the cantonal government set the amount of this allowance, which may
give the decree a basis (`BihLaw.Findings.Bih3236CrossCheck.travel_compatible_under_federal_law`). -/
theorem conflict_allowance : GenuineConflict law decreeTravel :=
  ⟨.travelAllowance, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, clash _⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the law's: the decree is unlawful where it sets the values. -/
theorem law_prevails : Prevails law decreeCoefficients .coefficientValues := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion (h.2.1 : Rank.bylaw = Rank.law)
  | posterior => exact Rank.noConfusion (h.2.1 : Rank.bylaw = Rank.law)
  | superior =>
    cases h.1 with
    | inl h => exact absurd h.2 (by decide)
    | inr h =>
      cases h with
      | inl h => exact Rank.noConfusion (h.2.1 : Rank.bylaw = Rank.constitution)
      | inr h => exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a decree that sets none of these matters is no second rule for them. -/
theorem no_collision_other (m : Matter) (h : m ≠ .coefficientValues) : ¬ Collide law decreeCoefficients m :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih3236
