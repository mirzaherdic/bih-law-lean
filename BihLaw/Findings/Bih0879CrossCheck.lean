import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0879, cross-check (MH-1162)

Second formalization, written without reading `BihLaw.Findings.Bih0879` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1162 and the articles in `corpus/`.

**HBŽ Zakon o zdravstvenoj zaštiti** (11/05, 10/22; 10/22 changed only čl. 43 to 46):

* čl. 121 st. 2: "Obdukcija se provodi: - kad postoji sumnja ili je očito da je smrt uzrokovana krivičnim djelom …;
  - kada je to potrebno radi zaštite zdravlja građana, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi
  stručni medicinski razlozi; - kada zahtjev za obdukciju postavi obitelj umrlog građanina; - kada građani umru u
  zdravstvenoj ustanovi."
* čl. 122 st. 1: "Kada je građanin umro u zdravstvenoj ustanovi ravnatelj, na zahtjev osobe iz uže obitelji, odnosno
  staratelja umrlog građanina, može odlučiti da se obdukcija ne provodi."
* čl. 122 st. 2: "Obdukcija se mora provesti: - ako se radi o neprirodnoj ili nagloj smrti; - ako smrt nastupi tijekom
  dijagnostičkog ili terapeutskog zahvata, i - ako to izričito zahtijeva doktor medicine koji je liječio umrloga."

**Readings.** The three items of čl. 122 st. 2 are alternatives (each has its own 'ako'); the 'i' joins the list.
Čl. 122 st. 1 does not say which autopsies of čl. 121 st. 2 it lifts. It is not worded as an exception to
čl. 121 ('izuzetno' is missing), and it is not narrower than the health ground: that ground covers deaths outside an
institution, st. 1 covers deaths in one without that ground. It is strictly narrower than the last item of
čl. 121 st. 2 (every death in an institution): there it is the special rule and prevails
(`settled_institution_ground`), so st. 1 keeps its use without reaching the health ground.
-/

namespace BihLaw.Findings.Bih0879CrossCheck

open BihLaw

structure Situation where
  /-- "umro u zdravstvenoj ustanovi" -/
  diedInInstitution : Bool
  /-- "na zahtjev osobe iz uže obitelji, odnosno staratelja" that there be no autopsy -/
  familyAsksNone : Bool
  /-- "neprirodna ili nagla smrt" -/
  unnaturalOrSudden : Bool
  /-- "tijekom dijagnostičkog ili terapeutskog zahvata" -/
  duringIntervention : Bool
  /-- "izričito zahtijeva doktor medicine koji je liječio umrloga" -/
  treatingDoctorDemands : Bool
  /-- an infectious disease is suspected: a fact the assessment of the health ground can rest on (compare čl. 119
  st. 2, 'smrt nastupila od zarazne bolesti') -/
  infectionSuspected : Bool

/-- Whether the autopsy is carried out. -/
abbrev Conduct := Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22"
    article }

/-- The health ground of čl. 121 st. 2 alineja 2. -/
def healthReasons : OpenTerm Situation :=
  { term := "kada je to potrebno radi zaštite zdravlja građana, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi"
    source := src "čl. 121 st. 2 alineja 2"
    decidedBy := "the doctor establishing the cause of death and the health authorities"
    why := "whether medical reasons require an autopsy is a professional assessment of the single death" }

/-- čl. 121 st. 2 alineja 2: with such reasons the autopsy is carried out, wherever the person died. -/
def autopsyDuty : Norm Situation Conduct :=
  { source := src "čl. 121 st. 2 alineja 2"
    enacted := 20051228
    scope := fun s => healthReasons.Holds s
    deontic := .duty fun _ c => c = true }

/-- čl. 121 st. 2 alineja 4: carried out for every death in a health institution. -/
def institutionDuty : Norm Situation Conduct :=
  { source := src "čl. 121 st. 2 alineja 4"
    enacted := 20051228
    scope := fun s => s.diedInInstitution = true
    deontic := .duty fun _ c => c = true }

/-- čl. 122 st. 1, with st. 2 as its exception: the director may decide that there is no autopsy. -/
def waiver : Norm Situation Conduct :=
  { source := src "čl. 122 st. 1"
    enacted := 20051228
    scope := fun s => s.diedInInstitution = true ∧ s.familyAsksNone = true
    exceptions :=
      [{ source := src "čl. 122 st. 2"
         holds := fun s => s.unnaturalOrSudden = true ∨ s.duringIntervention = true ∨ s.treatingDoctorDemands = true }]
    deontic := .permission fun _ c => c = false }

/-- A patient dies in hospital, naturally and not suddenly, with an infectious disease suspected; the family asks for
no autopsy; no intervention was under way and the treating doctor demands none. -/
def hospitalInfection : Situation := ⟨true, true, false, false, false, true⟩

/-- The same death without the suspicion. -/
def hospitalPlain : Situation := ⟨true, true, false, false, false, false⟩

/-- A death at home with an infectious disease suspected. -/
def homeInfection : Situation := ⟨false, false, false, false, false, true⟩

theorem waiver_applies : waiver.applies hospitalInfection := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [waiver, List.mem_singleton] at he
  subst he
  simp [hospitalInfection]

/-- If epidemiological reasons are found to require the autopsy of the hospital patient, čl. 121 st. 2 has it carried
out and čl. 122 st. 1 lets the director leave it out. That neither rule is the special one needs only that the health
ground is what it says: it can be met by a death at home (`hHome`) and need not be met by every hospital death
(`hPlain`). The conditions then cross, and no clause orders them. -/
theorem conflict (h : healthReasons.Holds hospitalInfection) (hHome : healthReasons.Holds homeInfection)
    (hPlain : ¬ healthReasons.Holds hospitalPlain) : GenuineConflict autopsyDuty waiver := by
  refine ⟨hospitalInfection, ⟨Norm.applies_of_no_exceptions rfl h, waiver_applies, false, rfl, ?_⟩, ?_⟩
  · intro hc
    cases hc
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · refine not_moreSpecific_of (t := homeInfection) hHome ?_
      intro hw
      cases hw.1
    · exact not_moreSpecific_of (t := hospitalPlain) ⟨rfl, rfl⟩ hPlain

/-- Against the last item of čl. 121 st. 2 (every death in an institution) the waiver is the special rule: settled. -/
theorem settled_institution_ground : Settled waiver institutionDuty := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, false, false, false, false⟩, rfl, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro hw
  cases hw.2

end BihLaw.Findings.Bih0879CrossCheck
