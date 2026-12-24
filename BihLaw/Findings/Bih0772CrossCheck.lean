import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0772, cross-check (MH-1133)

Second formalization, written without reading `BihLaw.Findings.Bih0772` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim (the finding's `defect`) and the texts in `corpus/`.

**The duty** (Zakon o građenju, Službene novine Srednjobosanskog kantona 10/14, 1/25):

* čl. 31 st. 1: "Izuzetno od odredbi člana 30. ovoga zakona, odobrenje za građenje nije potrebno: … g) za bunar za vodu ili
  cisternu za vodu, zapremine do 10 m3; …".
* čl. 31 st. 2: "Za građevine iz stava (1) ovoga člana investitor je obavezan pribaviti urbanističku saglasnost i u postupku
  izdavanja urbanističke saglasnosti riješiti imovinsko pravne odnose u skladu sa članom 36. ovoga zakona."
* čl. 70 st. 1 tač. a: the inspector orders the removal of a building "ako se gradi ili je izgrađena bez odobrenja za
  građenje, odnosno urbanističke saglasnosti građevina iz člana 31. ovoga zakona".

**What makes it impossible** (Zakon o prostornom uređenju, Službene novine Srednjobosanskog kantona 11/14, 1/25):

* čl. 67 st. 4: "Izuzetno od odredbe stava (1) ovoga člana, za građevinu koja se namjerava graditi u prostoru za koji su
  doneseni detaljni planski dokumenti (zoning-plan, regulacijski plan ili urbanistički projekt) ne izdaje se urbanistička
  saglasnost, nego Ministarstvo ili općinska služba izdaju lokacijsku informaciju."
* čl. 60 st. 2 tač. a: a "građevina" is "građevine svih vrsta", so a cistern too.
* čl. 78 st. 1: a consent is valid for one year (st. 2: exceptionally one more).

**Readings.**

* "urbanistička saglasnost" in čl. 31 st. 2 is the act of that name (Zakon o prostornom uređenju čl. 62), not the location
  information. The two laws were adopted at one session and keep the acts apart: Zakon o građenju čl. 34 ("urbanističku
  saglasnost i lokacijsku informaciju"), čl. 35 st. 2 tač. a ("urbanistička saglasnost … ili lokacijska informacija"), and
  a location information is valid for a year in which "se mora podnijeti zahtjev za izdavanje odobrenja za građenje"
  (čl. 84 st. 1), with no exception for works that need no permit, unlike the consent (čl. 78 st. 1 "osim ako, prema
  posebnom propisu, nije potrebno odobrenje za građenje"). If the location information were enough, the duty could be met
  (`meetable_on_wide_reading`).
* A consent issued before the detailed plan was adopted and still valid would meet the duty: the situation says whether the
  investor has one.
* The duty concerns the investor who builds. That he could give the work up is no way of meeting it, as with any duty to
  hold a consent for a work.
* čl. 31 st. 2 speaks of "građevine"; works of st. 1 that are no building (tač. a) are outside. The volume limit of
  tač. g and h is encoded; the other limits are part of what the point names.
* The solar panels (čl. 31 st. 1 tač. n; Zakon o prostornom uređenju čl. 60 st. 4) are another case and are left out: čl. 31
  st. 3–4, added in 2025, regulate their consent.
-/

namespace BihLaw.Findings.Bih0772CrossCheck

open BihLaw

/-- What is built (čl. 31 st. 1; the points are grouped where nothing here turns on the difference). -/
inductive Rad where
  /-- tač. g: a well or cistern for water, of so many litres -/
  | bunarIliCisterna (litara : Nat)
  /-- tač. h: a septic tank, of so many litres, on the parcel of a permitted building -/
  | septickaJama (litara : Nat)
  /-- another building of st. 1, the solar panels of tač. n left out (see the header; narrowed after the comparison) -/
  | drugaGradjevinaStava1
  /-- a work of st. 1 that is no building (tač. a: replacing equipment, regular maintenance) -/
  | radKojiNijeGradjevina
  /-- a building that needs a permit (čl. 30) -/
  | gradjevinaSaOdobrenjem
  deriving Repr, DecidableEq

/-- "Građevine iz stava (1)": the limit of tač. g and h is 10 m3, that is 10 000 litres. -/
def GradjevinaStava1 : Rad → Prop
  | .bunarIliCisterna l => l ≤ 10000
  | .septickaJama l => l ≤ 10000
  | .drugaGradjevinaStava1 => True
  | .radKojiNijeGradjevina => False
  | .gradjevinaSaOdobrenjem => False

structure Situation where
  /-- the investor builds in Srednjobosanski kanton (čl. 1) -/
  uKantonu : Bool
  rad : Rad
  /-- a zoning plan, regulation plan or urban planning project has been adopted for the area -/
  detaljniPlanDonesen : Bool
  /-- the investor holds a still valid consent issued before that -/
  ranijaVazecaSaglasnost : Bool
  deriving Repr, DecidableEq

/-- The act on the planning conditions the investor asks for and gets from the Ministry or the municipal service, if any. -/
inductive Akt where
  | urbanistickaSaglasnost
  | lokacijskaInformacija
  | nijedan
  deriving Repr, DecidableEq

def gradjenje (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
    gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article }

/-- Which act can be issued (Zakon o prostornom uređenju čl. 67 st. 1 and 4, čl. 79 st. 1): the consent where there is no
detailed plan, the location information where there is one. -/
def MozeSeIzdati (s : Situation) : Akt → Prop
  | .urbanistickaSaglasnost => s.detaljniPlanDonesen = false
  | .lokacijskaInformacija => s.detaljniPlanDonesen = true
  | .nijedan => True

/-- The investor has an urban planning consent: an earlier one that is still valid, or one that is issued to him, which it
can be only where čl. 67 allows. -/
def ImaSaglasnost (s : Situation) (a : Akt) : Prop :=
  MozeSeIzdati s a ∧ (s.ranijaVazecaSaglasnost = true ∨ a = .urbanistickaSaglasnost)

/-- čl. 31 st. 2: the investor of a building of st. 1 in the canton must obtain an urban planning consent. -/
def pribavitiSaglasnost : Norm Situation Akt :=
  { source := gradjenje "čl. 31 st. 2",
    scope := fun s => s.uKantonu = true ∧ GradjevinaStava1 s.rad,
    deontic := .duty ImaSaglasnost }

/-- A cistern of 8 m3 on a parcel in an area of Travnik with an adopted regulation plan; no earlier consent. -/
def witness : Situation := ⟨true, .bunarIliCisterna 8000, true, false⟩

/-- Every building of st. 1 in an area with a detailed plan, without an earlier consent: the duty cannot be met. -/
theorem impossible_with_detailed_plan (s : Situation) (hk : s.uKantonu = true) (hr : GradjevinaStava1 s.rad)
    (hp : s.detaljniPlanDonesen = true) (hn : s.ranijaVazecaSaglasnost = false) :
    ImpossibleDutyAt pribavitiSaglasnost s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hk, hr⟩, ?_⟩
  intro a ⟨hi, h⟩
  rcases h with h | h
  · rw [hn] at h; cases h
  · subst h
    have hi' : s.detaljniPlanDonesen = false := hi
    rw [hp] at hi'; cases hi'

/-- The owner building the cistern must obtain an urban planning consent (čl. 31 st. 2), and in the area of a regulation
plan none is issued (Zakon o prostornom uređenju čl. 67 st. 4). -/
theorem defect : ImpossibleDuty pribavitiSaglasnost :=
  ⟨witness, impossible_with_detailed_plan witness rfl (by simp [witness, GradjevinaStava1]) rfl rfl⟩

/-- Control: where no detailed plan is adopted, the duty can be met. -/
theorem meetable_without_plan (s : Situation) (hp : s.detaljniPlanDonesen = false) :
    ImaSaglasnost s .urbanistickaSaglasnost :=
  ⟨hp, Or.inr rfl⟩

/-- The other reading: if the location information counted as the consent, the duty could always be met. -/
theorem meetable_on_wide_reading :
    ¬ ImpossibleDuty { pribavitiSaglasnost with
        deontic := .duty fun s a => MozeSeIzdati s a ∧ (s.ranijaVazecaSaglasnost = true ∨ a ≠ .nijedan) } :=
  not_impossibleDuty_of_meetable rfl fun s _ => by
    cases h : s.detaljniPlanDonesen
    · exact ⟨.urbanistickaSaglasnost, h, Or.inr (by decide)⟩
    · exact ⟨.lokacijskaInformacija, h, Or.inr (by decide)⟩

end BihLaw.Findings.Bih0772CrossCheck
