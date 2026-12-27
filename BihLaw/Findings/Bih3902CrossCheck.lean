import BihLaw.Defeasible

/-!
# BIH-3902, cross-check (MH-2606): ban on organisations other than unions and works councils in a company vs freedom of association

Written from the articles, before the first module was opened. Zakon o privrednim društvima (ZPD), Službene novine Federacije BiH 81/15, 75/21.

* ZPD čl. 43: 'U društvu se ne mogu osnivati organizacije i provoditi aktivnosti koje nemaju karakter sindikata i sindikalnih aktivnosti, te
  vijeća zaposlenika u skladu sa Zakonom o radu i Zakonom o vijeću zaposlenika.'
* ZPD čl. 371 tač. a: fined is a person who 'u društvu osnuje ili organizira osnivanje organizacija, ili provodi aktivnosti protivno odredbama
  člana 43. ovog zakona'.
* European Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima, …'; st. 2: 'Ova prava neće biti
  ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u interesu …'; second sentence: lawful restrictions on
  'pripadnici oružanih snaga, policije ili državne administracije' are not forbidden.
* Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.'

**Necessity** is an open term, an exception of the freedom, taken as a hypothesis on the witness. The ban has no exception and names none of the aims.

**'U društvu'** is read as in čl. 42 ('Zaposleni u društvu mogu organizirati sindikat'): an organisation of the company's employees as such. The other
reading, only on the company's premises or in its working time, is a control: a club that meets elsewhere is then outside the ban.
The freedom gives no right to the employer's rooms or working time; the witness uses neither.
-/

namespace BihLaw.Findings.Bih3902CrossCheck

inductive Character where
  | union
  | worksCouncil
  | other
  deriving DecidableEq

/-- Employees of a company under the ZPD who want to associate. -/
structure Case where
  /-- The organisation would be one 'u društvu': of this FBiH company's employees as such. -/
  inCompany : Bool
  character : Character
  /-- It would use the employer's premises or working time. -/
  onPremises : Bool
  /-- 'mirno': peaceful aims and means. -/
  peaceful : Bool
  /-- 'pripadnici oružanih snaga, policije ili državne administracije'. -/
  stateService : Bool

inductive Act where
  /-- Founds the organisation or carries on its activity. -/
  | associate
  | refrain
  deriving DecidableEq

def banSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima",
    gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 43, čl. 371 tač. a" }

def freedomSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99", article := "čl. 11 st. 1" }

def limitsSource : Source := { freedomSource with article := "čl. 11 st. 2" }

/-- Whether the restriction is needed in a democratic society for one of the listed aims. -/
def necessary : OpenTerm Case :=
  { term := "neohodan u demokratskom društvu u interesu nacionalne sigurnosti ili javne sigurnosti, u cilju sprječavanja nereda ili zločina, zaštite zdravlja ili morala ili zaštite prava sloboda drugih"
    source := limitsSource
    decidedBy := "the court (last the Constitutional Court of BiH and the European Court of Human Rights)"
    why := "it asks for a weighing of the restriction against its aim" }

/-- ZPD čl. 43 with čl. 371 tač. a (quoted above). Conditions: in a company; neither a union nor a works council. Complying: not founding it and not
carrying on its activity. -/
def ban : Norm Case Act :=
  { source := banSource
    enacted := 20151022
    scope := fun s => s.inCompany = true ∧ s.character = .other
    deontic := .duty fun _ a => a = .refrain }

/-- Convention čl. 11 st. 1 (quoted above): everyone may associate peacefully. Exceptions: a restriction laid down by law that is necessary (st. 2),
and the services of st. 2, second sentence. It stands above the laws (Constitution of BiH čl. II st. 2). -/
def freedom : Norm Case Act :=
  { source := freedomSource
    scope := fun s => s.peaceful = true
    exceptions := [⟨limitsSource, necessary.Holds⟩, ⟨limitsSource, fun s => s.stateService = true⟩]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ _ => True }

/-- Employees of a company found a hiking club for their free time, away from its premises. -/
def witness : Case :=
  { inCompany := true, character := .other, onPremises := false, peaceful := true, stateService := false }

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact Bool.false_ne_true

theorem unsettled : ¬ Settled freedom ban ∧ ¬ Settled ban freedom :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: employees of a company found a hiking club for their free time. Čl. 43 forbids it, because it is no union and no works
council, and čl. 371 tač. a fines the founder. Convention čl. 11 lets them, unless the ban is necessary for one of the listed aims. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict freedom ban :=
  ⟨witness, ⟨freedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .associate, trivial, fun h => Act.noConfusion h⟩, unsettled⟩

/-- The Convention is the norm to apply (Constitution of BiH čl. II st. 2). -/
theorem freedom_outranks_ban : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr (by show Rank.law ≠ Rank.constitution; decide)), fun h => h⟩

/-- Control: where the ban is necessary, nothing collides. -/
theorem no_collision_if_necessary (s : Case) (h : necessary.Holds s) : ¬ Collide freedom ban s :=
  not_collide_of_defeated_left ⟨⟨limitsSource, necessary.Holds⟩, List.Mem.head _, h⟩

/-- Control: a union or a works council is outside the ban. -/
theorem no_collision_for_union (s : Case) (h : s.character ≠ .other) : ¬ Collide freedom ban s :=
  fun hc => h hc.2.1.1.2

/-- Reading not taken: 'u društvu' means on the premises or in working time. -/
def banOnPremises : Norm Case Act :=
  { ban with scope := fun s => s.inCompany = true ∧ s.character = .other ∧ s.onPremises = true }

/-- Control: on that reading a club that meets elsewhere is free. -/
theorem no_collision_if_premises_only : ¬ Collide freedom banOnPremises witness :=
  fun hc => Bool.false_ne_true hc.2.1.1.2.2

/-! ## Added after the comparison with the first module, on the norms above, unchanged -/

/-- The first module's witness in these terms: the club of the staff is founded in the company's canteen, after work. -/
def canteenWitness : Case := { witness with onPremises := true }

/-- Also where 'u društvu' means the premises only, the norms conflict: the club founded in the canteen falls under that ban too. -/
theorem conflict_if_premises_only (h : ¬ necessary.Holds canteenWitness) : GenuineConflict freedom banOnPremises := by
  refine ⟨canteenWitness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .associate, trivial, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact Bool.false_ne_true

end BihLaw.Findings.Bih3902CrossCheck
