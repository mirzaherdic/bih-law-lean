import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0880, cross-check (MH-1162)

Second formalization, written without reading `BihLaw.Findings.Bih0880` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1162 and the articles in `corpus/`.

**HBŽ Zakon o zdravstvenoj zaštiti** (11/05, 10/22; 10/22 changed only čl. 43 to 46):

* čl. 122 st. 1: "Kada je građanin umro u zdravstvenoj ustanovi ravnatelj, na zahtjev osobe iz uže obitelji, odnosno
  staratelja umrlog građanina, može odlučiti da se obdukcija ne provodi."
* čl. 122 st. 2: "Obdukcija se mora provesti: - ako se radi o neprirodnoj ili nagloj smrti; - ako smrt nastupi tijekom
  dijagnostičkog ili terapeutskog zahvata, i - ako to izričito zahtijeva doktor medicine koji je liječio umrloga."

**FBiH Zakon o zdravstvenoj zaštiti** (46/10, 75/13):

* čl. 209 st. 1: the director, "na zahtjev člana uže porodice umrlog lica, i to: bračni ili vanbračni drug, punoljetno
  dijete, roditelj, punoljetni brat ili sestra umrlog lica, odnosno staratelja umrlog lica može odlučiti da se
  obdukcija ne provodi".
* čl. 209 st. 2: "Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: … 3) ako smrt nastupi u roku od 24 časa
  od prijema lica u zdravstvenu ustanovu; …"
* čl. 226 st. 1 tač. 2: a fine for the health institution that does not carry out an autopsy under čl. 208 and
  čl. 209 st. 2.

**Readings.** The three items of the cantonal st. 2 are alternatives. A death within 24 hours of admission is not by
that fact a 'nagla smrt': the time runs from admission, not from the onset of the illness, and the federal law lists
the ground beside unnatural death and death of unknown cause. The witness is a patient at the end of a long illness.
The spouse, who asks in the witness, is close family under both laws. The cantonal law has no clause giving way to
the federal one here.
-/

namespace BihLaw.Findings.Bih0880CrossCheck

open BihLaw

structure Situation where
  /-- the institution is in the Hercegbosanska županija -/
  inCanton : Bool
  /-- "umro u zdravstvenoj ustanovi" -/
  diedInInstitution : Bool
  /-- hours from admission to death -/
  hoursSinceAdmission : Nat
  /-- a member of the close family (in the federal law's list too) or the guardian asks that there be no autopsy -/
  familyAsksNone : Bool
  /-- "neprirodna ili nagla smrt" -/
  unnaturalOrSudden : Bool
  /-- "tijekom dijagnostičkog ili terapeutskog zahvata" -/
  duringIntervention : Bool
  /-- "izričito zahtijeva doktor medicine koji je liječio umrloga" -/
  treatingDoctorDemands : Bool

/-- Whether the autopsy is carried out. -/
abbrev Conduct := Bool

/-- HBŽ čl. 122 st. 1, with st. 2 as its exception. -/
def waiver : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "10", rank := .law
        act := "Zakon o zdravstvenoj zaštiti"
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22"
        article := "čl. 122 st. 1" }
    enacted := 20051228
    scope := fun s => s.inCanton = true ∧ s.diedInInstitution = true ∧ s.familyAsksNone = true
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "10", rank := .law
            act := "Zakon o zdravstvenoj zaštiti"
            gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22"
            article := "čl. 122 st. 2" }
         holds := fun s => s.unnaturalOrSudden = true ∨ s.duringIntervention = true ∨ s.treatingDoctorDemands = true }]
    deontic := .permission fun _ c => c = false }

/-- FBiH čl. 209 st. 2 tač. 3: the autopsy must be carried out, whatever the family asks. -/
def mandatory : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o zdravstvenoj zaštiti"
        gazette := "Službene novine Federacije BiH 46/10, 75/13"
        article := "čl. 209 st. 2 tač. 3" }
    enacted := 20100810
    scope := fun s => s.diedInInstitution = true ∧ s.hoursSinceAdmission ≤ 24
    deontic := .duty fun _ c => c = true }

/-- A patient at the end of a long illness dies ten hours after admission to a hospital in the canton; the spouse
asks for no autopsy; no intervention was under way and the treating doctor demands none. -/
def tenHours : Situation := ⟨true, true, 10, true, false, false, false⟩

/-- The cantonal law lets the director leave out the autopsy the federal law makes mandatory. The laws are of two
legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict waiver mandatory := by
  refine ⟨tenHours, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_, false, rfl, ?_⟩, ?_⟩
  · intro e he
    simp only [waiver, List.mem_singleton] at he
    subst he
    simp [tenHours]
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩
  · intro hc
    cases hc
  · exact unsettled_of_order_ne (by simp [waiver, mandatory]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih0880CrossCheck
