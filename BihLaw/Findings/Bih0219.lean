import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0219: rights in rem entered when a land register folio is established: every reported right proved by a public deed or a certified private deed (FBiH ZZK čl. 69 st. 2) vs only rights proved by public deeds whose content stems from the owner or that the owner acknowledges (Pravilnik o postupanju u zemljišnoknjižnim stvarima čl. 17 st. 2)

Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 19/03, 54/04, 61/22; čl. 69
as in 19/03, changed by neither amending law; not an official consolidated text) and the Federal Minister of Justice's
Pravilnik o postupanju u zemljišnoknjižnim stvarima (Službene novine Federacije BiH 5/03, 10/07, 80/11, 6/22, 101/23;
čl. 17 as in 5/03, Croatian version, changed by none of the amending rulebooks). The rulebook was made under the High
Representative's law 58/02 (preamble: čl. 27 st. 2 and čl. 34 of that law), which is not in `corpus/`; the collision is
with the law in force, 19/03. Formalized in MH-140.

Law čl. 69 st. 2: 'Prilikom uspostavljanja zemljišnoknjižnog uloška upisuju se ograničenja vlasništva i stvarna prava na
tuđoj stvari: 1) ako su prijavljena zemljišnoknjižnom uredu, 2) da su dokazana javnom ispravom ili javno ovjerenom
privatnom ispravom.' St. 3: if the owner contests the reported right and makes the contest probable, 'to će se
zabilježiti u zemljišnu knjigu'.

Rulebook čl. 17 st. 2: 'Ograničenja vlasništva i stvarna prava se prilikom uspostave zemljišnoknjižnog uloška upisuju
samo ako su prijavljena zemljišnoknjižnom uredu i ako su dokazana javnim ispravama čiji sadržaj potiče od vlasnika
odnosno nositelja prava izjednačenog sa nekretninom ili su od njega priznata. Ukoliko vlasnik odnosno nositelj prava
izjednačenog sa nekretninom osporava prijavljeno ograničenje ili stvarno pravo, ono će, ukoliko je učinjeno vjerojatnim,
biti osigurano upisom zabilježbe. …'

Modelling choices.
* Situation: a restriction of ownership or a right in rem in another's property, considered by the land register office
  when it establishes a folio (law čl. 63, 66), with the facts the two texts test: reported to the office; proved by a
  public deed, or by a publicly certified private deed; the public deed's content stems from the owner; the owner
  acknowledges the right; the owner contests it.
* Conduct: whether the office enters the right in the folio.
* The law's two conditions are joined (1) and 2)); either kind of deed suffices. Its st. 3 adds a note of a probable
  contest and does not take the entry away; the witness has no contest, so st. 3 does not arise.
* The rulebook's 'samo ako' is read as a prohibition outside its conditions. 'ili su od njega priznata' is read in the
  way least favourable to a collision: a right the owner acknowledges may be entered whatever deed proves it. Its second
  sentence (a contested right secured by a note) is written as an `Exception`: the prohibition is not read as reaching
  a contested right, whose fate that sentence decides. The witness is uncontested, so neither reading of that sentence
  matters.
* A final decision of an administrative body establishing a servitude is a public deed ('javna isprava'; the act does
  not define the term, this is its usual meaning, and law čl. 64 tač. 6 counts 'sudske odluke i odluke drugih organa o
  pravima na nekretninama' among the evidence) whose content does not stem from the owner. The FBiH Zakon o stvarnim
  pravima (66/13, 100/13) čl. 204 st. 2 lets 'nadležni organ vlasti u postupku izvlaštenja, komasacije' establish a real
  servitude, and st. 4 entitles its holder 'ishoditi upis stečenoga prava u zemljišnoj knjizi'.
* No priority clause: neither text yields to the other. The rulebook's basis (čl. 27 st. 2 and 34 of the law: the
  archive, receiving and registering requests) does not cover the conditions of entries at establishment.
-/

namespace BihLaw.Findings.Bih0219

/-- A restriction of ownership or right in rem in another's property, as the land register office considers it when
it establishes a folio. -/
structure Claim where
  /-- A land register folio is being established (law čl. 63, 66; 'prilikom uspostavljanja zemljišnoknjižnog
  uloška'). -/
  establishing : Bool
  /-- The right was reported to the land register office ('prijavljena zemljišnoknjižnom uredu'). -/
  reported : Bool
  /-- It is proved by a public deed ('javnom ispravom', 'javnim ispravama'). -/
  publicDeed : Bool
  /-- It is proved by a publicly certified private deed ('javno ovjerenom privatnom ispravom'). -/
  certifiedPrivateDeed : Bool
  /-- The public deed's content stems from the owner ('čiji sadržaj potiče od vlasnika'). -/
  contentFromOwner : Bool
  /-- The owner acknowledges the right ('ili su od njega priznata'). -/
  ownerAcknowledges : Bool
  /-- The owner contests the reported right ('osporava prijavljeno ograničenje ili stvarno pravo'). -/
  ownerContests : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03, 54/04, 61/22", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupanju u zemljišnoknjižnim stvarima",
    gazette := "Službene novine Federacije BiH 5/03, 10/07, 80/11, 6/22, 101/23", article }

/-- Law čl. 69 st. 2: "Prilikom uspostavljanja zemljišnoknjižnog uloška upisuju se ograničenja vlasništva i stvarna
prava na tuđoj stvari: 1) ako su prijavljena zemljišnoknjižnom uredu, 2) da su dokazana javnom ispravom ili javno
ovjerenom privatnom ispravom."

Conditions encoded: a folio is being established; the right was reported; it is proved by a public deed or by a
publicly certified private deed. Compliant: the right is entered. -/
def lawEnter : Norm Claim Bool :=
  { source := lawSource "čl. 69 st. 2"
    scope := fun c => c.establishing = true ∧ c.reported = true ∧
      (c.publicDeed = true ∨ c.certifiedPrivateDeed = true)
    deontic := .duty fun _ enter => enter = true }

/-- Rulebook čl. 17 st. 2, first sentence: "Ograničenja vlasništva i stvarna prava se prilikom uspostave
zemljišnoknjižnog uloška upisuju samo ako su prijavljena zemljišnoknjižnom uredu i ako su dokazana javnim ispravama čiji
sadržaj potiče od vlasnika odnosno nositelja prava izjednačenog sa nekretninom ili su od njega priznata."

Conditions encoded: a folio is being established, and it is not the case that the right was reported and is either
proved by a public deed whose content stems from the owner or acknowledged by him. Compliant: the right is not entered.
Exception: the second sentence of the paragraph ("Ukoliko vlasnik … osporava prijavljeno ograničenje ili stvarno pravo,
ono će, ukoliko je učinjeno vjerojatnim, biti osigurano upisom zabilježbe"), for a contested right. -/
def rulebookOnly : Norm Claim Bool :=
  { source := rulebookSource "čl. 17 st. 2"
    scope := fun c => c.establishing = true ∧
      ¬ (c.reported = true ∧ ((c.publicDeed = true ∧ c.contentFromOwner = true) ∨ c.ownerAcknowledges = true))
    exceptions := [{ source := rulebookSource "čl. 17 st. 2 sentence 2", holds := fun c => c.ownerContests = true }]
    deontic := .duty fun _ enter => enter = false }

/-- Witness: a folio is established for a parcel; a neighbour reports a real servitude of passage over it, established
by a final decision of the competent authority in an expropriation procedure, and proves it with that decision. The
owner neither acknowledges nor contests it. -/
def witness : Claim :=
  { establishing := true, reported := true, publicDeed := true, certifiedPrivateDeed := false,
    contentFromOwner := false, ownerAcknowledges := false, ownerContests := false }

theorem collide : Collide rulebookOnly lawEnter witness := by
  refine ⟨⟨⟨rfl, ?_⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  · intro ⟨_, h⟩
    cases h with
    | inl h => exact Bool.noConfusion h.2
    | inr h => exact Bool.noConfusion h
  · intro e he
    simp [rulebookOnly] at he
    subst he
    exact Bool.noConfusion
  · intro c ⟨h₁, h₂⟩
    rw [h₁] at h₂
    exact Bool.noConfusion h₂

/-- The witness in words: a land register folio is established for a parcel. A neighbour reports to the office a real
servitude of passage over it, established by a final decision of the competent authority in an expropriation
procedure (FBiH Zakon o stvarnim pravima čl. 204 st. 2), and proves it with that decision, a public deed. The owner
neither acknowledges the servitude nor contests it. Law čl. 69 st. 2 requires the office to enter it: it was reported
and is proved by a public deed. Rulebook čl. 17 st. 2 allows its entry only if the public deed's content stems from the
owner or the owner acknowledges it, neither of which holds, so the office may not enter it. No conduct honours both.
The rulebook is a bylaw of the law; neither yields to the other, and specialis and posterior do not reach across ranks:
the collision is genuine. -/
theorem conflict : GenuineConflict rulebookOnly lawEnter :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (c : Claim) (ha : lawEnter.applies c) (hb : rulebookOnly.applies c) :
    Prevails lawEnter rulebookOnly c :=
  (superior_beats_posterior (a := lawEnter) (b := rulebookOnly) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Control: where the owner acknowledges the right, the rulebook does not forbid its entry, so nothing collides. -/
theorem no_collision_if_acknowledged (c : Claim) (hr : c.reported = true) (hack : c.ownerAcknowledges = true) :
    ¬ Collide rulebookOnly lawEnter c :=
  fun ⟨⟨⟨_, hn⟩, _⟩, _⟩ => hn ⟨hr, Or.inr hack⟩

end BihLaw.Findings.Bih0219
