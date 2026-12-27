import BihLaw.Defeasible

/-!
# BIH-3930, cross-check (MH-2612)

Second formalization, written from the claim and the articles in `corpus/` only.

Owners in a residential building want cameras in its common parts. The state law on personal data protection asks for the consent of
co-owners with at least 2/3 of the shares (čl. 57 st. 7). The property law of Brčko District lets a bare majority decide on an improvement
of the common parts if it bears the cost and the outvoted are not harmed (čl. 107 st. 2).

* `conflict`: that permission against the 2/3 of the state law, where the clause of čl. 207 st. 1 does not reach the matter.
* `settled_if_clause_reaches`: if the clause for special laws covers it, the property law gives way and nothing is left to decide.
* `unanimity_meets_two_thirds`: čl. 107 st. 1 (all co-owners) does not collide with a minimum of 2/3.
* `conflict_if_two_thirds_suffice`: it would if čl. 57 st. 7 said that 2/3 are enough.
* `two_thirds_meets_both`, `no_conflict_in_transition`: controls.
-/

namespace BihLaw.Findings.Bih3930CrossCheck

inductive Costs where
  /-- Borne by the co-owners who decided. -/
  | majority
  /-- Paid from the common reserve. -/
  | reserve
  | everyone
  deriving DecidableEq

/-- Work on a building in co-ownership with separate ownership of its units. -/
structure Situation where
  /-- 'stambena, odnosno poslovno-stambena zgrada' (state čl. 57 st. 7). -/
  residential : Bool
  /-- The work is done on common parts or devices. -/
  commonParts : Bool
  /-- The work sets up video surveillance that makes recordings kept in a system (state čl. 4 tač. dd). -/
  cameras : Bool
  /-- All shares in the property. -/
  shares : Nat
  /-- The work counts as 'vanredni poslovi', which st. 1 of the official text leaves out (the laws of the entities leave out regular
  management; the word is kept as published). -/
  extraordinary : Bool
  /-- The reserve can pay for the work and still meet the needs of regular maintenance. -/
  reserveSuffices : Bool
  /-- By a natural person for personal or household activities only (state čl. 5 st. 2). -/
  household : Bool
  /-- By a competent authority against crime (state čl. 5 st. 3). -/
  crimePrevention : Bool
  /-- The processing had begun before the state law entered into force (8. 3. 2025). -/
  begunBefore : Bool
  /-- `YYYYMMDD`. -/
  date : Nat

structure Conduct where
  /-- The work is carried out. -/
  done : Bool
  /-- Shares of the co-owners who agreed. -/
  agreed : Nat
  costs : Costs

def propertyLaw (article : String) : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o vlasništvu i drugim stvarnim pravima"
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)"
    article := article }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- Whether the work is an improvement. The law neither defines the word nor names cameras. -/
def improvement : OpenTerm Situation :=
  { term := "poboljšanja zajedničkih dijelova i uređaja nekretnine"
    source := propertyLaw "čl. 107 st. 1"
    decidedBy := "the court in a dispute between the co-owners"
    why := "The law does not define an improvement; whether new equipment in the common parts is one is judged case by case." }

/-- Whether the improvement harms the outvoted co-owners. -/
def harm : OpenTerm Situation :=
  { term := "neće ići suviše na štetu nadglasanih suvlasnika"
    source := propertyLaw "čl. 107 st. 2"
    decidedBy := "the court in a dispute between the co-owners"
    why := "The law gives no measure of the harm; with cameras the privacy of the outvoted has to be weighed too." }

/-- čl. 107 st. 2: 'Izuzetno, od odredbe stava 1 ovog člana, pristanak svih suvlasnika nije potereban ako suvlasnici koji zajedno imaju većinu
suvlasničkih dijelova odluče da se izvrši poboljšanje, i da će oni sami snositi troškove ili se ti troškovi mogu pokriti iz
rezerve, ne ugrožavajući time mogućnost da se iz rezerve podmire potrebe redovnog održavanja, pod uslovom da ta poboljšanja
neće ići suviše na štetu nadglasanih suvlasnika.' It departs from st. 1, so it is for improvements st. 1 covers. -/
def majorityMayImprove : Norm Situation Conduct :=
  { source := propertyLaw "čl. 107 st. 2"
    enacted := 20011014
    scope := fun s => s.commonParts = true ∧ s.extraordinary = false ∧ improvement.Holds s ∧ ¬ harm.Holds s
    deontic := .permission fun s c => s.shares < 2 * c.agreed ∧ c.agreed ≤ s.shares ∧
      (c.costs = .majority ∨ (c.costs = .reserve ∧ s.reserveSuffices = true)) }

/-- čl. 107 st. 1: 'Za donošenje odluke o preduzimanju poboljšanja zajedničkih dijelova i uređaja nekretnine potreban je pristanak svih
suvlasnika nekretnine, osim za one poslove koji se smatraju vanrednim poslovima.' The way out of st. 2 is the norm above; here st. 1 stands alone. -/
def allMustAgree : Norm Situation Conduct :=
  { source := propertyLaw "čl. 107 st. 1"
    enacted := 20011014
    scope := fun s => s.commonParts = true ∧ improvement.Holds s
    exceptions := [{ source := propertyLaw "čl. 107 st. 1", holds := fun s => s.extraordinary = true }]
    deontic := .duty fun s c => c.done = true → c.agreed = s.shares }

/-- State čl. 57 st. 7: 'Za uspostavljanje videonadzora u stambenim, odnosno poslovno-stambenim zgradama potrebna je saglasnost suvlasnika koji
čine najmanje 2/3 suvlasničkih dijelova. Videonadzorom se može obuhvatiti samo pristup ulasku i izlasku iz stambene zgrade, te zajedničke
prostorije u stambenim zgradama.' It is applied after 210 days from 8. 3. 2025 (čl. 120). -/
def cameraScope (s : Situation) : Prop :=
  s.residential = true ∧ s.commonParts = true ∧ s.cameras = true ∧ 20251005 ≤ s.date

/-- Čl. 5 st. 2 and 3 and čl. 116 st. 2 ('dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine'). -/
def cameraExceptions : List (Exception Situation) :=
  [ { source := protectionLaw "čl. 5 st. 2", holds := fun s => s.household = true },
    { source := protectionLaw "čl. 5 st. 3", holds := fun s => s.crimePrevention = true },
    { source := protectionLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]

/-- Čl. 57 st. 7 read as written, 'potrebna je … najmanje': without 2/3 no cameras. -/
def twoThirds : Norm Situation Conduct :=
  { source := protectionLaw "čl. 57 st. 7"
    enacted := 20250308
    scope := cameraScope
    exceptions := cameraExceptions
    deontic := .duty fun s c => c.done = true → 2 * s.shares ≤ 3 * c.agreed }

/-- A block of flats with 100 shares; in December 2026 its owners consider cameras at the entrance and in the stairwell. -/
def witness : Situation :=
  { residential := true, commonParts := true, cameras := true, shares := 100, extraordinary := false, reserveSuffices := false,
    household := false, crimePrevention := false, begunBefore := false, date := 20261201 }

theorem twoThirds_applies : twoThirds.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [twoThirds, cameraExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- Owners of 60 of 100 shares decide to put in cameras and pay for them themselves. If cameras are an improvement and the outvoted
are not harmed, the property law lets them; the state law wants the owners of 67 shares. Two legal orders, and no clause of either
law is taken to give way (for the other reading of čl. 207 st. 1: `settled_if_clause_reaches`). -/
theorem conflict (hi : improvement.Holds witness) (hh : ¬ harm.Holds witness) :
    GenuineConflict majorityMayImprove twoThirds := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, hi, hh⟩, ?_⟩, twoThirds_applies, ⟨true, 60, .majority⟩, ?_, ?_⟩, ?_⟩
  · intro e he; cases he
  · simp [witness]
  · simp [witness]
  · exact unsettled_of_order_ne (by simp [majorityMayImprove, twoThirds, propertyLaw, protectionLaw]) (fun h => h) (fun h => h)

/-- čl. 207 st. 1: 'Sticanje, promjena, pravni efekti i prestanak stvarnih prava od stupanja na snagu ovog zakona prosuđuju se prema njegovim
odredbama, ako ovim ili posebnim zakonom nije drugačije određeno.' On this reading management by the co-owners is a legal effect
of their ownership and the state law, which names cameras, is the special law. -/
def majorityMayImproveUnlessSpecialLaw : Norm Situation Conduct :=
  { majorityMayImprove with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

/-- If the clause reaches the matter, the 2/3 prevail and the collision is no defect. -/
theorem settled_if_clause_reaches : Settled twoThirds majorityMayImproveUnlessSpecialLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, majorityMayImproveUnlessSpecialLaw, majorityMayImprove, twoThirds, propertyLaw, protectionLaw])
  | posterior => exact absurd h.1 (by simp [SameOrder, majorityMayImproveUnlessSpecialLaw, majorityMayImprove, twoThirds, propertyLaw, protectionLaw])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, majorityMayImproveUnlessSpecialLaw, majorityMayImprove, twoThirds, propertyLaw, protectionLaw])
    · exact absurd h.1 (by simp [majorityMayImproveUnlessSpecialLaw, majorityMayImprove, propertyLaw])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: the consent of all meets a minimum of 2/3, so st. 1 and čl. 57 st. 7 never collide. -/
theorem unanimity_meets_two_thirds (s : Situation) : ¬ Collide allMustAgree twoThirds s := by
  rintro ⟨_, _, h⟩
  refine h ⟨true, s.shares, .everyone⟩ ⟨fun _ => rfl, fun _ => ?_⟩
  show 2 * s.shares ≤ 3 * s.shares
  omega

/-- The other reading of čl. 57 st. 7: 2/3 are also enough. -/
def twoThirdsSuffice : Norm Situation Conduct :=
  { twoThirds with deontic := .permission fun s c => 2 * s.shares ≤ 3 * c.agreed ∧ c.agreed ≤ s.shares }

/-- On that reading st. 1 collides too: owners of 70 shares could go ahead by the state law and not by the property law. -/
theorem conflict_if_two_thirds_suffice (hi : improvement.Holds witness) :
    GenuineConflict twoThirdsSuffice allMustAgree := by
  refine ⟨witness, ⟨twoThirds_applies, ⟨⟨rfl, hi⟩, ?_⟩, ⟨true, 70, .everyone⟩, ?_, ?_⟩, ?_⟩
  · intro e he
    simp only [allMustAgree, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]
  · simp [witness]
  · simp [witness]
  · exact unsettled_of_order_ne (by simp [allMustAgree, twoThirdsSuffice, twoThirds, propertyLaw, protectionLaw]) (fun h => h) (fun h => h)

/-- Control: a majority that also reaches 2/3 and pays itself uses the permission and keeps the state law. -/
theorem two_thirds_meets_both :
    (∃ c : Conduct, c.done = true ∧ witness.shares < 2 * c.agreed ∧ c.agreed ≤ witness.shares ∧ c.costs = .majority ∧
      2 * witness.shares ≤ 3 * c.agreed) :=
  ⟨⟨true, 67, .majority⟩, by simp [witness]⟩

/-- Control: cameras in use before the state law need not be aligned before 8. 3. 2027. -/
theorem no_conflict_in_transition (s : Situation) (hb : s.begunBefore = true) (hd : s.date ≤ 20270308) :
    ¬ Collide majorityMayImprove twoThirds s :=
  not_collide_of_defeated_right (a := majorityMayImprove) (b := twoThirds)
    ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)), hb, hd⟩

end BihLaw.Findings.Bih3930CrossCheck
