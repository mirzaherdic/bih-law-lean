import BihLaw.Defeasible

/-!
# BIH-4237, cross-check (MH-3946)

Second formalization, written without reading `BihLaw.Findings.Bih4237` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3946 and the texts in `corpus/`.

**House rules of the prison in Sarajevo, čl. 76.** St. 1: "Osuđena osoba koja je počinila teški disciplinski prekršaj, a
ovlaštena službena osoba procjeni da bi osuđena osoba svojim boravkom u kolektivu ugrozila sigurnost zavoda, ta osoba se
izdvaja u posebnu prostoriju, do pokretanja disciplinskog postupka." St. 3: the stay counts towards the penalty. St. 4:
"Ako osuđena osoba poslije redovnog radnog vremena, nedjeljom ili u neradne dane izvrši težu povredu ovog pravilnika
dežurni zavoda može je izdvojiti u posebnu prostoriju zavoda i odmah o tome obavijestiti direktora zavoda."

**FBiH law on the execution of sanctions.** Čl. 15 st. 1: "Osuđene osobe izdržavaju kaznu zatvora, u pravilu, skupno."
St. 2: "Kada to zahtijeva zdravstveno stanje osuđene osobe ili kad je to predviđeno zakonom može se odrediti da osuđena
osoba izdržava kaznu odvojeno od ostalih." St. 3 and 4: men and women apart, minors as a rule apart from adults.
Čl. 99 st. 1: isolation of those who "zbog svojih postupaka predstavljaju ozbiljnu opasnost", up to a sixth of the
sentence and three months without a break; st. 6: "Rješenje u slučaju iz stava 1. ovog člana donosi rukovodilac ustanove
uz saglasnost Federalnog ministarstva". Čl. 96 st. 2 and 4, 97 st. 1: solitary confinement up to 20 days, a penalty the
commission imposes. No other article of the law lets a convicted adult be set apart inside the prison.

**The ban is read from čl. 15 st. 2**, which names the two cases; the law has no sentence "ne može se". 'Predviđeno
zakonom' is a law, not house rules: čl. 16 of the same law writes 'zakonima i propisima donesenim na osnovu tih zakona'
where it means both.
-/

namespace BihLaw.Findings.Bih4237CrossCheck

open BihLaw

/-- A convicted person in the prison in Sarajevo, before a disciplinary procedure is opened. -/
structure Situation where
  /-- serves a prison sentence there -/
  servesSentence : Bool
  /-- čl. 15 st. 4 of the law concerns minors -/
  adult : Bool
  /-- "počinila teški disciplinski prekršaj" (st. 1), "težu povredu" (st. 4); čl. 70, 71 -/
  seriousBreach : Bool
  /-- the authorised officer has judged that staying with the others would endanger the prison's safety (the officer's
  judgement is itself the condition of st. 1) -/
  officerJudgesDanger : Bool
  /-- "do pokretanja disciplinskog postupka" -/
  procedureOpened : Bool
  /-- "poslije redovnog radnog vremena, nedjeljom ili u neradne dane" (st. 4) -/
  outsideWorkingHours : Bool
  /-- "zahtijeva zdravstveno stanje osuđene osobe" (law čl. 15 st. 2) -/
  healthRequires : Bool
  /-- "ozbiljnu opasnost za sigurnost osoba i imovine ustanove" (law čl. 99 st. 1) -/
  seriousDanger : Bool
  sentenceDays : Nat

inductive Decider where
  | officer
  | commission
  | director
  deriving DecidableEq

/-- What is done with the person. -/
structure Conduct where
  /-- held in a special room apart from the others -/
  apart : Bool
  decidedBy : Decider
  /-- "uz saglasnost Federalnog ministarstva" -/
  ministryConsent : Bool
  days : Nat

def houseSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024"
    article := article }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article := "čl. 15 st. 2, čl. 99 st. 1 i 6" }

/-- St. 1: a serious breach, the officer's judgement of danger, no procedure opened yet. The person is put apart; the
paragraph names no director and no consent. -/
def mayPutApart : Norm Situation Conduct :=
  { source := houseSource "čl. 76 st. 1"
    scope := fun s => s.servesSentence = true ∧ s.seriousBreach = true ∧ s.officerJudgesDanger = true ∧
      s.procedureOpened = false
    deontic := .permission fun _ c => c.apart = true ∧ c.decidedBy = .officer }

/-- St. 4: outside working hours the officer on duty may do it and tells the director afterwards. -/
def dutyOfficerMay : Norm Situation Conduct :=
  { source := houseSource "čl. 76 st. 4"
    scope := fun s => s.servesSentence = true ∧ s.seriousBreach = true ∧ s.outsideWorkingHours = true
    deontic := .permission fun _ c => c.apart = true ∧ c.decidedBy = .officer }

/-- Law čl. 99 st. 1 and 6: isolation. -/
def Isolation (s : Situation) (c : Conduct) : Prop :=
  s.seriousDanger = true ∧ c.decidedBy = .director ∧ c.ministryConsent = true ∧
    6 * c.days ≤ s.sentenceDays ∧ c.days ≤ 90

/-- Law čl. 96 st. 2 and 97 st. 1: solitary confinement as a penalty, by the commission. -/
def Solitary (s : Situation) (c : Conduct) : Prop :=
  s.seriousBreach = true ∧ c.decidedBy = .commission ∧ c.days ≤ 20

/-- Law čl. 15 st. 2: an adult is apart from the others only for health or where a law provides it. -/
def onlyByLaw : Norm Situation Conduct :=
  { source := lawSource
    scope := fun s => s.servesSentence = true ∧ s.adult = true
    deontic := .duty fun s c => c.apart = true → s.healthRequires = true ∨ Isolation s c ∨ Solitary s c }

/-- An adult serving two years gets into a serious breach on a Sunday; the officer on duty judges that the person would
endanger the prison among the others. The person's health asks for nothing. Even a serious danger in the sense of čl. 99
is granted. -/
def witness : Situation :=
  { servesSentence := true, adult := true, seriousBreach := true, officerJudgesDanger := true,
    procedureOpened := false, outsideWorkingHours := true, healthRequires := false, seriousDanger := true,
    sentenceDays := 730 }

/-- The officer puts the person in the special room for a day. -/
def order : Conduct := { apart := true, decidedBy := .officer, ministryConsent := false, days := 1 }

theorem order_unlawful : ¬ (order.apart = true → witness.healthRequires = true ∨ Isolation witness order ∨
    Solitary witness order) := by
  simp [order, witness, Isolation, Solitary]

/-- **The conflict.** The witness falls under st. 1 (serious breach, danger judged, no procedure yet) and under čl. 15
(an adult serving a sentence). The house rules let the officer put the person apart; the law knows no such measure, and
its isolation for danger needs the director and the Ministry. The house rules are a bylaw, so nothing reconciles. -/
theorem conflict : GenuineConflict mayPutApart onlyByLaw := by
  refine ⟨witness, ⟨⟨by simp [mayPutApart, witness], by simp [mayPutApart]⟩,
    ⟨by simp [onlyByLaw, witness], by simp [onlyByLaw]⟩, order, ⟨rfl, rfl⟩, order_unlawful⟩, ?_⟩
  exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The same with st. 4, in the same situation. -/
theorem conflict_duty_officer : GenuineConflict dutyOfficerMay onlyByLaw := by
  refine ⟨witness, ⟨⟨by simp [dutyOfficerMay, witness], by simp [dutyOfficerMay]⟩,
    ⟨by simp [onlyByLaw, witness], by simp [onlyByLaw]⟩, order, ⟨rfl, rfl⟩, order_unlawful⟩, ?_⟩
  exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Control, the main objection: a stay until the procedure opens is no "izdržavanje kazne odvojeno", so čl. 15 st. 2 does
not speak of it. Against it: čl. 76 st. 3 counts the stay as days of the penalty, and st. 1 sets no longest time. -/
def onlyByLawNotBeforeProcedure : Norm Situation Conduct :=
  { onlyByLaw with
    exceptions := [{ source := lawSource, holds := fun s => s.procedureOpened = false }] }

theorem no_conflict_if_short_stay_is_outside :
    ¬ GenuineConflict mayPutApart onlyByLawNotBeforeProcedure := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, hg.1.1.1.2.2.2⟩) hg

end BihLaw.Findings.Bih4237CrossCheck
