import BihLaw.Defeasible

/-!
# BIH-3337, second formalization (MH-2483)

Written from the claim and the articles alone: the law on public gatherings of the Herzegovina-Neretva Canton (4/00 with 13/08
applied by the project), the Constitution of BiH and the European Convention (the Court's unofficial Bosnian translation).

The cantonal law forbids religious communities to organise political gatherings, whatever the gathering is about and however
it is held. The Constitution and the Convention give everyone the freedom of peaceful assembly without discrimination on the
ground of religion. The Convention lets a law restrict that freedom only where this is 'neohodan u demokratskom društvu' for
one of the listed aims (čl. 11 st. 2). Neither text says when a ban is necessary or when a difference is discrimination, so both are
open terms, and the theorem holds if, in the witness situation, a court finds the ban unnecessary or discriminatory.
-/

namespace BihLaw.Findings.Bih3337CrossCheck

inductive Organiser where
  | religiousCommunity
  | politicalParty
  | citizensAssociation
  | naturalPerson
  deriving Repr, DecidableEq

/-- Someone wants to organise a gathering on the territory of the canton. -/
structure Situation where
  organiser : Organiser
  /-- a gathering of citizens in an open or closed space (čl. 2 st. 1 of the cantonal law) -/
  publicGathering : Bool
  /-- organised to express opinions publicly or to pursue political interests ("ostvarivanja političkih interesa građana") -/
  political : Bool
  /-- "mirno okupljanje" -/
  peaceful : Bool
  /-- the organiser is a foreign person (Convention čl. 16 leaves the political activity of aliens to the states) -/
  foreign : Bool
  /-- BiH has derogated from čl. 11 in war or another public emergency (Convention čl. 15) -/
  derogation : Bool
  /-- the gathering is aimed at destroying the rights of the Convention (čl. 17) -/
  aimedAgainstRights : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | organise
  | refrain
  deriving Repr, DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article }

def constitution (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

/-- Is the ban necessary for one of the aims of čl. 11 st. 2 in this situation? The words are the translation's. -/
def necessary : OpenTerm Situation :=
  { term := "neohodan u demokratskom društvu"
    source := convention "čl. 11 st. 2"
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text names the aims but not when a restriction is necessary for them; that is weighed in each case" }

/-- Is it discrimination to forbid a religious community what others may do? -/
def discriminatory : OpenTerm Situation :=
  { term := "bez diskriminacije"
    source := convention "čl. 14"
    decidedBy := "the court deciding on the misdemeanour, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text lists the grounds, religion among them, but not when a difference has a sufficient reason" }

/-- Čl. 2 st. 2: "Vjerske zajednice ne mogu organizovati političke skupove." Čl. 17 st. 5: "Novčanom kaznom od 2000 KM kaznit će
se za prekršaj vjerska zajednica ako organizje politički skup a odgovorno lice u istoj novčanom kaznom od 500 KM (član. 2. stav
2.)". A political gathering is one of čl. 2 st. 1, held "u svrhu javnog izražavanja misli ili ostvarivanja političkih interesa
građana". No exception, no weighing, and no condition that the gathering be unpeaceful. In force since 1. 8. 2000, the eighth
day after 24. 7. 2000. -/
def ban : Norm Situation Conduct :=
  { source := cantonal "čl. 2 st. 2; čl. 17 st. 5"
    enacted := 20000801
    scope := fun s => s.organiser = .religiousCommunity ∧ s.publicGathering = true ∧ s.political = true
    deontic := .duty fun _ c => c = .refrain }

/-- What takes a case out of the freedom.
* Čl. 11 st. 2: "Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u
  interesu nacionalne sigurnosti ili javne sigurnosti, u cilju sprječavanja nereda ili zločina, zaštite zdravlja ili morala ili
  zaštite prava sloboda drugih." With čl. 14: a restriction that discriminates is not saved by being necessary. That the ban is
  laid down by a law is granted. Members of the armed forces, the police and the state administration (second subparagraph) are
  no organisers here.
* Čl. 15 (derogation in an emergency), čl. 16 (political activity of aliens), čl. 17 (abuse of rights). -/
def limits : List (Exception Situation) :=
  [ ⟨convention "čl. 11 st. 2; čl. 14", fun s => necessary.Holds s ∧ ¬ discriminatory.Holds s⟩,
    ⟨convention "čl. 15", fun s => s.derogation = true⟩,
    ⟨convention "čl. 16", fun s => s.foreign = true ∧ s.political = true⟩,
    ⟨convention "čl. 17", fun s => s.aimedAgainstRights = true⟩ ]

/-- Ustav BiH čl. II st. 3: "Sva lica na teritoriji Bosne i Hercegovine uživaju ljudska prava i slobode iz stava 2. ovog člana,
što uključuje: … i) Slobodu mirnog okupljanja i slobodu udruživanja s drugima." St. 4: "Uživanje prava i sloboda, predviđenih u
ovom članu …, osigurano je svim licima u Bosni i Hercegovini bez diskriminacije po bilo kojem osnovu kao što je … vjera, političko i
drugo mišljenje …". St. 3 gives the rights "iz stava 2.", those of the Convention, so with the Convention's limits. "Sva lica"
is read to take in a religious community as an organiser. -/
def freedom : Norm Situation Conduct :=
  { source := constitution "čl. II st. 3 tač. i; čl. II st. 4"
    enacted := 19951214
    scope := fun s => s.peaceful = true
    exceptions := limits
    deontic := .permission fun _ c => c = .organise }

/-- Convention čl. 11 st. 1: "Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima …". Čl. 14: "Uživanje prava i
sloboda predviđenih ovom konvencijom osigurava se bez diskriminacije po bilo kojoj osnovi, kao što su … vjeroispovijest, političko ili
drugo mišljenje …". Ustav BiH čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def conventionFreedom : Norm Situation Conduct :=
  { freedom with
    source := convention "čl. 11 st. 1, 2; čl. 14"
    enacted := 0
    outranks := fun src => src.rank ≠ .constitution }

/-- A registered religious community of the canton calls its members and neighbours to a quiet hour in its own hall against a
draft budget. No disorder, threat to health or morals, or harm to others' rights is in sight. A citizens' association could
hold the same gathering. The cantonal law forbids it to the community because of who it is; the freedom covers it as a
peaceful gathering of "svako". -/
def witness : Situation :=
  { organiser := .religiousCommunity, publicGathering := true, political := true, peaceful := true
    foreign := false, derogation := false, aimedAgainstRights := false }

/-- No limit of the freedom reaches the witness if the ban is unnecessary there or discriminates. -/
theorem freedom_applies (h : ¬ necessary.Holds witness ∨ discriminatory.Holds witness) :
    freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, limits, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · intro ⟨hn, hd⟩
    rcases h with h | h
    · exact h hn
    · exact hd h
  · intro h'; cases h'
  · intro h'; cases h'.1
  · intro h'; cases h'

/-- **BIH-3337.** If in the witness situation the ban is not necessary in a democratic society, or discriminates, the
Constitution lets the community organise the gathering and the cantonal law forbids it. The Constitution prevails (čl. III
st. 3 b), which does not reconcile the two. -/
theorem conflict (h : ¬ necessary.Holds witness ∨ discriminatory.Holds witness) : GenuineConflict freedom ban :=
  ⟨witness, ⟨freedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .organise, rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The same against the Convention itself. -/
theorem conflict_convention (h : ¬ necessary.Holds witness ∨ discriminatory.Holds witness) :
    GenuineConflict conventionFreedom ban :=
  ⟨witness, ⟨freedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .organise, rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: where the ban is necessary and does not discriminate, the freedom gives way and nothing collides. -/
theorem no_conflict_if_necessary (s : Situation) (hn : necessary.Holds s) (hd : ¬ discriminatory.Holds s) :
    ¬ GenuineConflictAt freedom ban s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hn, hd⟩)

/-- Control: a gathering that is not political is not forbidden to a religious community. -/
theorem no_conflict_if_not_political (s : Situation) (h : s.political = false) :
    ¬ GenuineConflictAt freedom ban s := by
  intro hg
  have h' := hg.1.2.1.1.2.2
  rw [h] at h'; cases h'

/-- Control: another organiser is not touched by the ban. -/
theorem no_conflict_for_others (s : Situation) (h : s.organiser ≠ .religiousCommunity) :
    ¬ GenuineConflictAt freedom ban s :=
  fun hg => h hg.1.2.1.1.1

end BihLaw.Findings.Bih3337CrossCheck
