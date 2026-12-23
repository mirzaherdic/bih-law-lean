import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0748: national composition of the employees of the BPK Ministry of Internal Affairs (with its Police Administration): by the last census (Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde čl. 4) vs proportional representation in the ministries of a canton by the 1991 census until Annex 7 is fully implemented (Ustav Federacije Bosne i Hercegovine čl. V.1 tač. c)

Formalized in MH-770; the Bosansko-podrinjski counterpart of BIH-0390 (Unsko-sanski).

Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 6/15), čl. 4: 'Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na
teritoriji kantona, prema posljednjem važećem popisu stanovništva u BiH.' čl. 5 st. 1: 'Uprava policije je kantonalna
uprava u sastavu Ministarstva.'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21),
čl. 4 st. 1: 'Struktura policijskih službenika u Upravi policije odražava nacionalni sastav stanovništva na teritoriji
koju obuhvata Kanton prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.'

Ustav Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/94 … 88/08, amendments I–CIX), čl. V.1: 'U
izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: a) … djelovat će u skladu sa ovim
ustavom; … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u
ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do
potpune provedbe Aneksa 7.' čl. IX.11a: the same principle for public institutions, 'ministarstva u … vladama kantona'
among them. čl. IX.7: 'Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući način će se koristiti za
sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede.' Amendment CXXVIII
(Službene novine Federacije BiH 79/22, correction 80/22) adds st. 2: 'Izuzetno od odredbe stava (1) ovog člana,
objavljeni rezultati posljednjeg popisa stanovništva u Bosni i Hercegovini koristit će se za izračunavanja koja
zahtijevaju demografske podatke a potrebna su za izbor delegata u Dom naroda.'

Modelling choices.
* Situation: one constituent people (or the Others), its share of the population of the canton's territory in the 1991
  census and in the last census (per mille), and the staff whose composition is being set: all employees of the Ministry
  with its Police Administration, or its police officers alone.
* Conduct: the target share (per mille) of that people among that staff.
* 'odražava nacionalnu strukturu (nacionalni sastav) stanovništva' and 'proporcionalno zastupljeni' are read alike: the
  composition matches the census shares; the national structure is that of the constituent peoples and the Others.
* The Police Administration is 'u sastavu Ministarstva' (čl. 5 st. 1), so 'ministarstva kantona' covers the same
  employees as čl. 4.
* 'posljednjem važećem popisu' is read as the last census held in Bosnia and Herzegovina. 'Važećem' could be argued to
  point to 1991 while the Constitution uses that census; the words name the last census, and Amendment CXXVIII opposes
  'posljednji popis' to that of 1991.
* The police officers are only part of the Ministry's employees, and čl. V.1 tač. c speaks of the ministry as a whole. So
  for čl. 4 st. 1 of the police law the collision is proved with čl. IX.7, which reaches every calculation that needs
  demographic data (`conflict_police`), not with čl. V.1 tač. c.
* Open term: 'do potpune provedbe Aneksa 7.' ('dok se Aneks 7. u potpunosti ne provede'), as in BIH-0390.
* The census figures are not legal texts and are not in corpus/: the witnesses use illustrative shares, and
  `conflict_of_shares_ne` proves the conflict for any people whose two shares differ.
* Priority: a cantonal law against the Constitution of the Federation: two legal orders, neither yields
  (`unsettled_of_order_ne`). The Constitution binds the canton by čl. V.1 tač. a, encoded as `outranks`; it is the norm to
  apply (`prevails`), which does not settle the collision.
-/

namespace BihLaw.Findings.Bih0748

/-- The staff whose national composition is being set. -/
inductive Staff where
  /-- all employees of the Ministry, its Police Administration included (interior law čl. 4) -/
  | allEmployees
  /-- the police officers of the Police Administration (police law čl. 4 st. 1) -/
  | policeOfficers
  deriving Repr, DecidableEq

/-- Setting the composition of the staff, for one people of the canton. -/
structure Staffing where
  staff : Staff
  /-- The people's share of the population of the canton's territory in the published 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census in Bosnia and Herzegovina, per mille. -/
  shareLast : Nat
  /-- The calculation is needed for electing delegates to the House of Peoples (Amendment CXXVIII). -/
  forHouseOfPeoples : Bool
  deriving Repr

def interiorSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15",
    article := "čl. 4" }

def policeSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
    article := "čl. 4 st. 1" }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX), 79/22, 80/22",
    article := article }

/-- Annex 7 not yet fully implemented (čl. V.1 tač. c, IX.7, IX.11a). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.",
    source := constitutionSource "čl. V.1 tač. c"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- Interior law čl. 4: 'Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na
teritoriji kantona, prema posljednjem važećem popisu stanovništva u BiH.'

Conditions encoded: the employees of the Ministry with its Police Administration. Compliant: the people's share among
them is its share in the last census. -/
def lastCensus : Norm Staffing Nat :=
  { source := interiorSource
    enacted := 20150703
    scope := fun s => s.staff = .allEmployees
    deontic := .duty fun s target => target = s.shareLast }

/-- Police law čl. 4 st. 1: 'Struktura policijskih službenika u Upravi policije odražava nacionalni sastav stanovništva na
teritoriji koju obuhvata Kanton prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.'

Conditions encoded: the police officers of the Police Administration. -/
def lastCensusPolice : Norm Staffing Nat :=
  { source := policeSource
    enacted := 20191113
    scope := fun s => s.staff = .policeOfficers
    deontic := .duty fun s target => target = s.shareLast }

/-- Ustav FBiH čl. V.1 tač. c: 'svaki kanton će: … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu
proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom
stanovništva iz 1991. godine do potpune provedbe Aneksa 7.' Priority over cantonal norms: čl. V.1 tač. a ('djelovat će
u skladu sa ovim ustavom').

Conditions encoded: the employees of a ministry of the canton, Annex 7 not fully implemented (open term). Compliant: the
people's share among the employees is its share in the 1991 census. -/
def census1991 : Norm Staffing Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => s.staff = .allEmployees ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s target => target = s.share1991 }

/-- Ustav FBiH čl. IX.7 st. 1: 'Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući način će se
koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede.'

Conditions encoded: any calculation that needs demographic data (every situation: a target share is one), Annex 7 not
fully implemented. Exception: st. 2 (Amendment CXXVIII), 'za izbor delegata u Dom naroda'. -/
def census1991AllCalculations : Norm Staffing Nat :=
  { source := constitutionSource "čl. IX.7 st. 1"
    scope := fun s => annex7Pending.Holds s
    exceptions := [{ source := constitutionSource "čl. IX.7 st. 2 (Amandman CXXVIII)",
                     holds := fun s => s.forHouseOfPeoples = true }]
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s target => target = s.share1991 }

/-- Wherever the two shares differ and Annex 7 is not fully implemented, čl. 4 and čl. V.1 tač. c collide genuinely: no
target matches both shares, and two legal orders with no yielding clause are not settled. -/
theorem conflict_of_shares_ne (s : Staffing) (hs : s.staff = .allEmployees) (hne : s.share1991 ≠ s.shareLast)
    (h : Determined [annex7Pending] s) : GenuineConflictAt lastCensus census1991 s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs,
      Norm.applies_of_no_exceptions rfl ⟨hs, h annex7Pending (List.Mem.head _)⟩,
      fun c ⟨h1, h2⟩ => hne (by simp only at h1 h2; rw [← h2, h1])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness (illustrative shares, not census figures): a people with 300 per mille of the canton's population in the
1991 census and 50 per mille in the last one. -/
def witness : Staffing :=
  { staff := .allEmployees, share1991 := 300, shareLast := 50, forHouseOfPeoples := false }

/-- The conflict. Witness: the BPK Ministry of Internal Affairs fills posts while Annex 7 is not fully implemented, and
a people's share of the canton's population differs between the 1991 census and the last one. Čl. 4 of the interior law
governs the composition of the Ministry's employees, and the Ministry is a ministry of the canton under čl. V.1 tač. c;
the first requires the share of the last census, the second that of 1991. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict lastCensus census1991 :=
  ⟨witness, conflict_of_shares_ne witness rfl (by decide) h⟩

/-- The same people and shares, for the police officers alone. -/
def policeWitness : Staffing := { witness with staff := .policeOfficers }

/-- Čl. 4 st. 1 of the police law collides with čl. IX.7 st. 1 in the same way: the share of the police officers is a
calculation that needs demographic data, and it does not serve the election of the House of Peoples. -/
theorem conflict_police (h : Determined [annex7Pending] policeWitness) :
    GenuineConflict lastCensusPolice census1991AllCalculations := by
  refine ⟨policeWitness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    ⟨h annex7Pending (List.Mem.head _), ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [census1991AllCalculations, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion
  · intro c ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- The Constitution is the norm to apply (čl. V.1 tač. a); it decides which norm governs but does not settle the
collision (`superior` does not reconcile). -/
theorem prevails (h : Determined [annex7Pending] witness) : Prevails census1991 lastCensus witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h annex7Pending (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    ⟨.superior, Or.inr (Or.inr ⟨"Bosansko-podrinjski", rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact Jurisdiction.noConfusion h.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: a people whose share is the same in both censuses: one target meets both norms. -/
theorem no_collision_equal_shares (s : Staffing) (h : s.share1991 = s.shareLast) :
    ¬ Collide lastCensus census1991 s :=
  fun ⟨_, _, hc⟩ => hc s.shareLast ⟨rfl, h.symm⟩

end BihLaw.Findings.Bih0748
