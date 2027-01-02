import BihLaw.Defeasible

/-!
# BIH-4238, cross-check (MH-3946)

Second formalization, written without reading `BihLaw.Findings.Bih4238` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3946 and the texts in `corpus/`.

**House rules of the prison in Zenica, čl. 173.** St. 1: "Osuđene osobe koje kontinuirano narušavaju bezbjednost Zavoda i
ugrožavaju sigurnost drugih osuđenih osoba i imovine mogu se izdvojiti iz kolektiva u posebne prostorije radi pojačanog
individualnog tretmana." St. 2: "Sektor za poslove odgoja-tretmana uz konsultacije sa Sektorom za poslove osiguranja donosi
odluku o određivanju i prekidu mjere". St. 3: "Izdvajanja iz kolektiva ne može biti kraće od 30 niti duže od 90 dana."

**FBiH law on the execution of sanctions.** Čl. 15 st. 2: "Kada to zahtijeva zdravstveno stanje osuđene osobe ili kad je
to predviđeno zakonom može se odrediti da osuđena osoba izdržava kaznu odvojeno od ostalih." Čl. 99 st. 1: isolation of
those who "zbog svojih postupaka predstavljaju ozbiljnu opasnost za sigurnost osoba i imovine ustanove", "u trajanju do
jedne šestine izrečene kazne", "ne može neprekidno trajati duže od tri mjeseca"; st. 6: "Rješenje … donosi rukovodilac
ustanove uz saglasnost Federalnog ministarstva". Čl. 96 and 97: solitary confinement up to 20 days, by the commission.
The ban is read from čl. 15 st. 2, which names the two cases. 'Predviđeno zakonom' is a law, not house rules: čl. 16
writes 'zakonima i propisima donesenim na osnovu tih zakona' where it means both.

The same house rules have the isolation of the law in čl. 129 to 134, by the director with the Ministry's consent; the
measure of čl. 173 stands beside it.
-/

namespace BihLaw.Findings.Bih4238CrossCheck

open BihLaw

/-- A convicted person in the prison in Zenica. -/
structure Situation where
  servesSentence : Bool
  /-- čl. 15 st. 4 of the law concerns minors -/
  adult : Bool
  /-- "kontinuirano narušavaju bezbjednost Zavoda" -/
  keepsBreakingSecurity : Bool
  /-- "i ugrožavaju sigurnost drugih osuđenih osoba i imovine" -/
  endangersOthersAndProperty : Bool
  /-- "zahtijeva zdravstveno stanje osuđene osobe" (law čl. 15 st. 2) -/
  healthRequires : Bool
  /-- "ozbiljnu opasnost za sigurnost osoba i imovine ustanove" (law čl. 99 st. 1) -/
  seriousDanger : Bool
  /-- a serious disciplinary breach of čl. 93 st. 4 items 1 to 8 (law čl. 96 st. 4) -/
  punishableBreach : Bool
  sentenceDays : Nat

inductive Decider where
  | treatmentSector
  | commission
  | director
  deriving DecidableEq

structure Conduct where
  /-- held apart from the others in special rooms -/
  apart : Bool
  decidedBy : Decider
  /-- "uz saglasnost Federalnog ministarstva" -/
  ministryConsent : Bool
  days : Nat

def houseSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
    gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017"
    article := "čl. 173 st. 1, 2 i 3" }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article := "čl. 15 st. 2, čl. 99 st. 1 i 6" }

/-- Čl. 173 st. 1 to 3: both conditions ("i"); apart for 30 to 90 days by decision of the treatment sector. -/
def sectorMay : Norm Situation Conduct :=
  { source := houseSource
    scope := fun s => s.servesSentence = true ∧ s.keepsBreakingSecurity = true ∧ s.endangersOthersAndProperty = true
    deontic := .permission fun _ c => c.apart = true ∧ c.decidedBy = .treatmentSector ∧ 30 ≤ c.days ∧ c.days ≤ 90 }

/-- Law čl. 99 st. 1 and 6: isolation. -/
def Isolation (s : Situation) (c : Conduct) : Prop :=
  s.seriousDanger = true ∧ c.decidedBy = .director ∧ c.ministryConsent = true ∧
    6 * c.days ≤ s.sentenceDays ∧ c.days ≤ 90

/-- Law čl. 96 st. 2 and 4, 97 st. 1: solitary confinement as a penalty, by the commission. -/
def Solitary (s : Situation) (c : Conduct) : Prop :=
  s.punishableBreach = true ∧ c.decidedBy = .commission ∧ c.days ≤ 20

/-- Law čl. 15 st. 2: an adult is apart from the others only for health or where a law provides it. -/
def onlyByLaw : Norm Situation Conduct :=
  { source := lawSource
    scope := fun s => s.servesSentence = true ∧ s.adult = true
    deontic := .duty fun s c => c.apart = true → s.healthRequires = true ∨ Isolation s c ∨ Solitary s c }

/-- An adult serving ten years who keeps breaking the prison's security and endangers other prisoners and property; the
serious danger of čl. 99 is granted, a penalty too; health asks for nothing. -/
def witness : Situation :=
  { servesSentence := true, adult := true, keepsBreakingSecurity := true, endangersOthersAndProperty := true,
    healthRequires := false, seriousDanger := true, punishableBreach := true, sentenceDays := 3650 }

/-- The treatment sector sets the person apart for 60 days, without the director and the Ministry. -/
def order : Conduct := { apart := true, decidedBy := .treatmentSector, ministryConsent := false, days := 60 }

/-- **The conflict.** The witness falls under čl. 173 st. 1 (both conditions) and čl. 15 st. 2 (an adult serving a
sentence). The sector's order is allowed by the house rules; under the law only the director, with the Ministry's consent,
can set a dangerous prisoner apart. 60 days are within the law's own limits, so the clash is about who decides. The house
rules are a bylaw, so nothing reconciles. -/
theorem conflict : GenuineConflict sectorMay onlyByLaw := by
  refine ⟨witness, ⟨⟨by simp [sectorMay, witness], by simp [sectorMay]⟩,
    ⟨by simp [onlyByLaw, witness], by simp [onlyByLaw]⟩, order, ⟨rfl, rfl, by decide, by decide⟩, ?_⟩, ?_⟩
  · simp [onlyByLaw, order, witness, Isolation, Solitary]
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Control: the same 60 days ordered by the director with the Ministry's consent are lawful. -/
theorem lawful_by_director : Isolation witness { order with decidedBy := .director, ministryConsent := true } := by
  simp [Isolation, witness, order]

/-- Control, the main objection: the measure is a form of treatment and no serving of the sentence apart (čl. 174 allows
lessons and sport), so čl. 15 st. 2 does not reach it. Against it: "izdvojiti iz kolektiva u posebne prostorije". -/
def onlyByLawNotTreatment : Norm Situation Conduct :=
  { onlyByLaw with
    deontic := .duty fun s c => c.apart = true ∧ c.decidedBy ≠ .treatmentSector →
      s.healthRequires = true ∨ Isolation s c ∨ Solitary s c }

theorem no_conflict_if_treatment_is_outside : ¬ GenuineConflict sectorMay onlyByLawNotTreatment := by
  intro ⟨s, ⟨_, _, c, hp, hn⟩, _⟩
  exact hn fun h => absurd hp.2.1 h.2

end BihLaw.Findings.Bih4238CrossCheck
