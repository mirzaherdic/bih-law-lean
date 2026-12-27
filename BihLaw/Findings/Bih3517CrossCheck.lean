import BihLaw.Defeasible

/-!
# BIH-3517, second formalization (MH-2511)

Written from the claim and the articles alone, before the first module was opened; the cross-check modules of BIH-0748 (the same
laws against the Federation's constitution) and BIH-1569 were read as models. Read: Ustav Bosansko-podrinjskog kantona Goražde
čl. 3, 33, 35; Zakon o unutrašnjim poslovima čl. 1–6, 14, 15; Zakon o policijskim službenicima čl. 1–5.

The provisions count different people, so a staffing has three parts: police officers, other employees of the Police Administration,
and the rest of the Ministry. The interior law counts all three together; the police officials law the officers; čl. 35 tač. f 'policija',
read here both as the officers and as the whole Police Administration; čl. 3 every body, so also the Ministry as a whole.
-/

namespace BihLaw.Findings.Bih3517CrossCheck

inductive People where
  | bosniaks | croats | serbs | others
  deriving DecidableEq

abbrev Count := People → Nat

def Count.total (b : Count) : Nat := b .bosniaks + b .croats + b .serbs + b .others

def Count.add (a b : Count) : Count := fun g => a g + b g

structure Situation where
  /-- the Ministry of Internal Affairs of Bosansko-podrinjski kanton with its Police Administration -/
  bpk : Bool
  /-- population of the canton with its municipalities, census of 1991 -/
  census1991 : Count
  /-- population of the canton by the 'posljednji važeći popis stanovništva u BiH' -/
  lastCensus : Count
  officers : Nat
  otherPolice : Nat
  restOfMinistry : Nat

structure Staffing where
  officers : Count
  otherPolice : Count
  restOfMinistry : Count

/-- The staffing fills the posts there are. -/
def Filled (s : Situation) (c : Staffing) : Prop :=
  c.officers.total = s.officers ∧ c.otherPolice.total = s.otherPolice ∧ c.restOfMinistry.total = s.restOfMinistry

/-- 'Odražava': each people's share of the staff is within `m` percentage points of its share of the population `p`. The
provisions give no figure, so the margin is a parameter. -/
def Reflects (m : Nat) (staff p : Count) : Prop :=
  ∀ g, 100 * staff g * p.total ≤ (100 * p g + m * p.total) * staff.total ∧
    100 * p g * staff.total ≤ (100 * staff g + m * staff.total) * p.total

def Staffing.police (c : Staffing) : Count := c.officers.add c.otherPolice
def Staffing.ministry (c : Staffing) : Count := c.police.add c.restOfMinistry

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution
    act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article := article }

/-- The term holds while Annex 7 is not fully implemented. -/
def annex7Pending : OpenTerm Situation :=
  { term := "do potpune provedbe Aneksa 7. Dejtonskog sporazuma"
    source := constitutionSource "čl. 35 tač. f"
    decidedBy := "not named by the Constitution of the canton; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion for when Annex 7 is fully implemented" }

/-- Zakon o unutrašnjim poslovima čl. 4: "Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu
stanovništva na teritoriji kantona, prema posljednjem važećem popisu stanovništva u BiH." In force on the eighth day after
publication on 25. 6. 2015. -/
def interiorLaw (m : Nat) : Norm Situation Staffing :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15"
        article := "čl. 4" }
    enacted := 20150703
    scope := fun s => s.bpk = true
    deontic := .duty fun s c => Filled s c ∧ Reflects m c.ministry s.lastCensus }

/-- Zakon o policijskim službenicima čl. 4 st. 1: "Struktura policijskih službenika u Upravi policije odražava nacionalni sastav
stanovništva na teritoriji koju obuhvata Kanton prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini." In force
on the eighth day after publication on 5. 11. 2019. -/
def officersLaw (m : Nat) : Norm Situation Staffing :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
        article := "čl. 4 st. 1" }
    enacted := 20191113
    scope := fun s => s.bpk = true
    deontic := .duty fun s c => Filled s c ∧ Reflects m c.officers s.lastCensus }

/-- Whom 'policija' in čl. 35 tač. f means. -/
inductive PoliceReading where
  | officersOnly
  | policeAdministration

def PoliceReading.count : PoliceReading → Staffing → Count
  | .officersOnly, c => c.officers
  | .policeAdministration, c => c.police

/-- Čl. 35 tač. f: "Vlada je nadležna za: … Osiguranje da nacionalna struktura policije odražava nacionalnu strukturu stanovništva
Kantona i Općina u sastavu Kantona sa popisom stanovništva iz 1991. godine, do potpune provedbe Aneksa 7. Dejtonskog
sporazuma." A task given to the Government is read as a duty: what it must secure is the structure. -/
def policeClause (r : PoliceReading) (k : Nat) : Norm Situation Staffing :=
  { source := constitutionSource "čl. 35 tač. f"
    scope := fun s => s.bpk = true ∧ annex7Pending.Holds s
    deontic := .duty fun s c => Filled s c ∧ Reflects k (r.count c) s.census1991 }

/-- Čl. 3: "Sastav svih organa u Bosansko-podrinjskom kantonu Goražde i općinama … osigurava zastupljenost konstitutivnih naroda
zajedno sa Ostalim u skladu sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7. Dejtonskog sporazuma."
Here for the Ministry, which includes the Police Administration. -/
def allBodies (k : Nat) : Norm Situation Staffing :=
  { source := constitutionSource "čl. 3"
    scope := fun s => s.bpk = true ∧ annex7Pending.Holds s
    deontic := .duty fun s c => Filled s c ∧ Reflects k c.ministry s.census1991 }

def population (b c s o : Nat) : Count
  | .bosniaks => b | .croats => c | .serbs => s | .others => o

/-- Illustrative figures, not census data (the corpus holds none): one people had 40 % in 1991 and 5 % in the last census; 40
officers, 2 other employees of the Police Administration, 2 of the rest of the Ministry. -/
def witness : Situation :=
  { bpk := true, census1991 := population 60 0 40 0, lastCensus := population 95 0 5 0
    officers := 40, otherPolice := 2, restOfMinistry := 2 }

theorem ministry_total {c : Staffing} (h : Filled witness c) : c.ministry.total = 44 := by
  obtain ⟨f1, f2, f3⟩ := h
  simp only [Staffing.ministry, Staffing.police, Count.add, Count.total, witness] at *
  omega

theorem police_total {c : Staffing} (h : Filled witness c) : c.police.total = 42 := by
  obtain ⟨f1, f2, _⟩ := h
  simp only [Staffing.police, Count.add, Count.total, witness] at *
  omega

/-- **BIH-3517.** The interior law against čl. 35 tač. f, on both readings of 'policija' and for all margins that add up to at most 30
points, while Annex 7 is not fully implemented. No staffing of the witness meets both: the constitution's 1991 share needs more
members of that people in the police than the law allows in the whole Ministry. A law against the constitution of its own legal
order is never settled. -/
theorem conflict (r : PoliceReading) (m k : Nat) (h : m + k ≤ 30) (h7 : Determined [annex7Pending] witness) :
    GenuineConflict (interiorLaw m) (policeClause r k) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.mem_singleton.2 rfl)⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [interiorLaw, policeClause, constitutionSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hf, ha⟩, ⟨_, hb⟩⟩
  have h1 := (ha .serbs).1
  have h2 := (hb .serbs).2
  rw [ministry_total hf] at h1
  cases r with
  | officersOnly =>
    have ht : c.officers.total = 40 := hf.1
    simp only [PoliceReading.count] at h2
    rw [ht] at h2
    simp only [Staffing.ministry, Staffing.police, Count.add, Count.total, witness, population] at h1 h2
    omega
  | policeAdministration =>
    simp only [PoliceReading.count] at h2
    rw [police_total hf] at h2
    simp only [Staffing.ministry, Staffing.police, Count.add, Count.total, witness, population] at h1 h2
    omega

/-- The police officials law against čl. 35 tač. f: the same officers. -/
theorem conflict_officers (m k : Nat) (h : m + k ≤ 30) (h7 : Determined [annex7Pending] witness) :
    GenuineConflict (officersLaw m) (policeClause .officersOnly k) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.mem_singleton.2 rfl)⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [officersLaw, policeClause, constitutionSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hf, ha⟩, ⟨_, hb⟩⟩
  have h1 := (ha .serbs).1
  have h2 := (hb .serbs).2
  have ht : c.officers.total = 40 := hf.1
  simp only [PoliceReading.count] at h2
  rw [ht] at h1 h2
  simp only [Count.total, witness, population] at h1 h2
  omega

/-- The interior law against čl. 3: the same staff. -/
theorem conflict_all_bodies (m k : Nat) (h : m + k ≤ 30) (h7 : Determined [annex7Pending] witness) :
    GenuineConflict (interiorLaw m) (allBodies k) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.mem_singleton.2 rfl)⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [interiorLaw, allBodies, constitutionSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hf, ha⟩, ⟨_, hb⟩⟩
  have h1 := (ha .serbs).1
  have h2 := (hb .serbs).2
  rw [ministry_total hf] at h1 h2
  simp only [Count.total, witness, population] at h1 h2
  omega

/-- Once Annex 7 is fully implemented nothing collides. -/
theorem no_collision_after_annex7 (r : PoliceReading) (m k : Nat) (s : Situation) (h : ¬ annex7Pending.Holds s) :
    ¬ Collide (interiorLaw m) (policeClause r k) s :=
  fun hc => h hc.2.1.1.2

end BihLaw.Findings.Bih3517CrossCheck
