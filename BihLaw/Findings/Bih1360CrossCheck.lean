import BihLaw.Defeasible

/-!
# BIH-1360, cross-check (MH-1687)

Second, independent formalization, written from the claim and the articles only.

An employee (namještenik) of a body of Unsko-sanski kanton loses the citizenship of BiH; the head of the body
issues the decision ending the employment and the employee appeals in time. May the decision be executed before
the Appeals Board decides?

* USK Zakon o državnoj službi čl. 53 st. 2 with čl. 52 tač. d) and čl. 84 st. 1: the appeal does not delay it.
* FBiH Zakon o namještenicima čl. 71 st. 4: the appeal delays it; the exceptions are čl. 70 st. 1 tač. 4), 9)
  and 10), and loss of citizenship is tač. 5).
-/

namespace BihLaw.Findings.Bih1360CrossCheck

open BihLaw

/-- The bodies the two laws name (USK čl. 1 and 93, FBiH čl. 1). -/
inductive Body where
  /-- An administrative body of the Federation. -/
  | federal
  /-- An administrative body of Unsko-sanski kanton. -/
  | uskCantonal
  /-- An administrative body of a city or municipality in Unsko-sanski kanton. -/
  | uskLocal
  /-- An administrative body of another canton, or of its cities and municipalities. -/
  | elsewhere
  deriving DecidableEq

inductive Status where
  | namjestenik
  | drzavniSluzbenik
  deriving DecidableEq

/-- Grounds on which the employment ends: USK čl. 52 st. 1 (letters), FBiH čl. 70 st. 1 (numbers). -/
inductive Ground where
  /-- FBiH 1): a written agreement. -/
  | agreement
  /-- USK a), FBiH 2). -/
  | resignation
  /-- USK b), FBiH 4): age or years of insurance. -/
  | retirement
  /-- USK c), FBiH 3). -/
  | fixedTermExpired
  /-- USK d), FBiH 5): 'gubitkom državljanstva Bosne i Hercegovine'. -/
  | lossOfCitizenship
  /-- USK e), FBiH 6). -/
  | foreignCitizenship
  /-- USK h), FBiH 7). -/
  | probation
  /-- USK i), FBiH 8). -/
  | negativeEvaluations
  /-- USK j), FBiH 9): serving a prison sentence of more than three months. -/
  | imprisonment
  /-- USK k), FBiH 10). -/
  | disciplinary
  /-- USK m), FBiH 11). -/
  | incapacity
  /-- USK l), FBiH 12). -/
  | falseDocuments
  /-- USK lj): the security measure banning the exercise of the profession; not in FBiH čl. 70. -/
  | professionalBan
  /-- USK f), g), n), nj), o); not in FBiH čl. 70. -/
  | otherCantonal
  deriving DecidableEq

/-- A decision ending someone's employment, and the appeal against it. -/
structure Situation where
  body : Body
  status : Status
  ground : Ground
  /-- The decision on the loss of citizenship is final ('na dan pravomoćnosti rješenja o gubitku tog
  državljanstva', FBiH čl. 70 st. 1 tač. 5). -/
  lossFinal : Bool
  /-- The head of the body issued the decision on the end of employment. -/
  decisionIssued : Bool
  /-- An appeal to the Appeals Board was lodged. -/
  appealLodged : Bool
  /-- Days from the receipt of the decision to the appeal. -/
  appealDay : Nat
  /-- The Appeals Board has decided the appeal. -/
  appealDecided : Bool
  /-- A special law provides otherwise for the body (USK čl. 93: 'ako posebnim zakonom nije drugačije propisano'). -/
  specialLaw : Bool

/-- What the head of the body does while the appeal is pending. -/
inductive Conduct where
  | execute
  | wait
  deriving DecidableEq

/-- An appeal lodged within 15 days (USK čl. 53 st. 2, FBiH čl. 71 st. 3: the same time limit) and not decided. -/
def PendingAppeal (s : Situation) : Prop :=
  s.decisionIssued = true ∧ s.appealLodged = true ∧ s.appealDay ≤ 15 ∧ s.appealDecided = false

/-- USK čl. 1 (cantonal administrative bodies) and čl. 93 (cities and municipalities, 'ako posebnim zakonom nije
drugačije propisano'). -/
def UskBody (s : Situation) : Prop :=
  s.body = .uskCantonal ∨ (s.body = .uskLocal ∧ s.specialLaw = false)

/-- The grounds of čl. 52 on which čl. 53 st. 2 takes the delaying effect away: b), c), d), j) and lj). -/
def UskNoDelay (g : Ground) : Prop :=
  g = .retirement ∨ g = .fixedTermExpired ∨ g = .lossOfCitizenship ∨ g = .imprisonment ∨ g = .professionalBan

/-- USK Zakon o državnoj službi, čl. 53 st. 2: "U slučaju prestanka radnog odnosa žalba odlaže izvršenje
rješenja, izuzev u slučajevima iz člana 52. tačka b), c), d), j) i lj)." Čl. 84 st. 1: "Odredbe ovog Zakona o
državnim službenicima koje se odnose na … prestanak radnog odnosa … primjenjuju se i na namještenike u organima
državne službe, ako ovim Zakonom nije drugačije propisano." So it governs both statuses; the third part of the
law (čl. 67–84) has no rule of its own on an appeal against the end of employment. 'Ovim Zakonom' names the
cantonal law only: it is no clause giving way to the federal one, and `yields` stays at its default.
As the appeal does not delay the decision, the head of the body may execute it at once. -/
def usk : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .law
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
    article := "čl. 53 st. 2, čl. 52 tač. d, čl. 84 st. 1" }
  enacted := 20170816
  scope s := UskBody s ∧ PendingAppeal s ∧ UskNoDelay s.ground
  deontic := .permission fun _ _ => True

/-- The decision rests on a ground 'navedenog u članu 70.' (čl. 71 st. 1); loss of citizenship counts from the
day the decision on it is final (tač. 5). -/
def FbihGround (s : Situation) : Prop :=
  s.ground ≠ .professionalBan ∧ s.ground ≠ .otherCantonal ∧
    (s.ground = .lossOfCitizenship → s.lossFinal = true)

def fbihSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := article

/-- FBiH Zakon o namještenicima, čl. 71 st. 4: "Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz
člana 70. stav (1) tačke 4), 9) i 10)." Čl. 1: the law governs "radno-pravni status namještenika u organima državne
uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". The exceptions are kept apart. While the appeal
is pending the head of the body must not execute the decision. `enacted` is not given: the wording is of 103/21,
whose day of entry into force the corpus does not record, and no date orders norms of two legal orders. -/
def fbih : Norm Situation Conduct where
  source := fbihSource "čl. 71 st. 4, čl. 1"
  scope s := s.status = .namjestenik ∧ PendingAppeal s ∧ FbihGround s
  exceptions := [
    { source := fbihSource "čl. 71 st. 4, čl. 70 st. 1 tač. 4", holds := fun s => s.ground = .retirement },
    { source := fbihSource "čl. 71 st. 4, čl. 70 st. 1 tač. 9", holds := fun s => s.ground = .imprisonment },
    { source := fbihSource "čl. 71 st. 4, čl. 70 st. 1 tač. 10", holds := fun s => s.ground = .disciplinary }]
  deontic := .duty fun _ c => c ≠ .execute

/-- An employee of a cantonal administrative body who lost the citizenship of BiH by a final decision and
appealed on the tenth day; the Appeals Board has not decided. -/
def witness : Situation where
  body := .uskCantonal
  status := .namjestenik
  ground := .lossOfCitizenship
  lossFinal := true
  decisionIssued := true
  appealLodged := true
  appealDay := 10
  appealDecided := false
  specialLaw := false

theorem usk_applies : usk.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨Or.inl rfl, ⟨rfl, rfl, by decide, rfl⟩, Or.inr (Or.inr (Or.inl rfl))⟩

theorem fbih_applies : fbih.applies witness := by
  refine ⟨⟨rfl, ⟨rfl, rfl, by decide, rfl⟩, by decide, by decide, fun _ => rfl⟩, ?_⟩
  intro e he
  simp only [fbih, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- Neither norm yields to the other, and they belong to two legal orders: no reconciling rule orders them. -/
theorem unsettled : ¬ Settled usk fbih ∧ ¬ Settled fbih usk :=
  unsettled_of_order_ne (by simp [usk, fbih, fbihSource]) (fun h => h) (fun h => h)

/-- **BIH-1360.** In `witness` the cantonal law governs (a cantonal body, čl. 1; an employee, čl. 84 st. 1; loss
of citizenship, čl. 52 tač. d) and lets the head of the body execute the decision despite the appeal; the federal
law governs too (an employee of a cantonal body, čl. 1; ground čl. 70 st. 1 tač. 5, not among the exceptions) and
forbids it until the Appeals Board decides. -/
theorem conflict : GenuineConflict usk fbih :=
  ⟨witness, ⟨usk_applies, fbih_applies, .execute, trivial, fun h => h rfl⟩, unsettled⟩

/-- Control: for retirement and imprisonment both laws deny the delaying effect, and nothing collides. -/
theorem no_conflict_where_both_except (s : Situation) (h : s.ground = .retirement ∨ s.ground = .imprisonment) :
    ¬ GenuineConflictAt usk fbih s := by
  apply not_genuine_of_defeated
  right
  rcases h with h | h
  · exact ⟨_, List.mem_cons_self _ _, h⟩
  · exact ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- Control: for a civil servant the federal law on employees does not apply, and nothing collides. -/
theorem no_conflict_for_civil_servant (s : Situation) (h : s.status = .drzavniSluzbenik) :
    ¬ GenuineConflictAt usk fbih s := by
  intro hg
  have h' : s.status = .namjestenik := hg.1.2.1.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih1360CrossCheck
