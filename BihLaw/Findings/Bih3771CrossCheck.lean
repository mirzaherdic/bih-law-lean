import BihLaw.Defeasible

/-!
# BIH-3771, second formalization (MH-2716)

Written from the claim and the articles alone. The Constitution of Republika Srpska gives the two seats of Vice-President to
the best placed candidates 'iz druga dva konstitutivna naroda' (čl. 83 st. 4). Protocol 12 forbids every public authority to
discriminate on the ground of national origin (čl. 1 st. 2) and secures every right set by law without discrimination (st. 1).

The situation is one candidate for President of Republika Srpska who was not elected President; the conduct is what the
public authority that establishes the result does with that candidate: declares them Vice-President or not.

Whether the difference čl. 83 st. 4 makes is 'diskriminacija' is an open term: the Protocol does not say when a difference
has a sufficient reason, and its preamble keeps room for measures with 'cilj i razumno opravdanje'. The Constitutional Court
of BiH determined it for this very paragraph and for the 'Ostali' (U 14/12 of 26 March 2015, §§ 62 to 72 and operative part:
contrary to čl. II st. 4 of the Constitution of BiH and čl. 1 of Protocol 12; in § 74 it left the provision in force).
The theorem takes the determination as a hypothesis.
-/

namespace BihLaw.Findings.Bih3771CrossCheck

/-- 'Srbi, Bošnjaci i Hrvati, kao konstitutivni narodi' (Constitution of RS čl. 1 st. 4). -/
inductive People where
  | serb
  | bosniak
  | croat
  deriving Repr, DecidableEq

/-- What the candidate declared on the list ('izjašnjenje o pripadnosti konstitutivnom narodu ili grupi ostalih',
Izborni zakon čl. 4.19 st. 4, 6). -/
inductive Affiliation where
  | constituent (p : People)
  | others
  | undeclared
  deriving Repr, DecidableEq

/-- A candidate from the list for President of Republika Srpska, after the count. -/
structure Situation where
  affiliation : Affiliation
  votes : Nat
  /-- Votes and people of the candidate elected President. Čl. 83 st. 4 speaks of 'druga dva' peoples, so it takes a
  President from one of the three. -/
  presidentVotes : Nat
  presidentPeople : People
  /-- The most votes won by any other candidate of each people, the elected President left out (0: there is none). -/
  bestRival : People → Nat
  /-- Terms in a row the candidate has just served in the office (čl. 83 st. 3). -/
  termsInARow : Nat
  citizenOfBiH : Bool
  age : Nat
  /-- 'upisan u Centralni birački spisak' -/
  inVotersRegister : Bool

/-- What the authority does. -/
structure Conduct where
  declaredVicePresident : Bool
  deriving Repr, DecidableEq

def rsSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := "čl. 83 st. 4 (with čl. 80 st. 5; čl. 83 st. 3)" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03"
    article := "čl. 1 st. 1, 2" }

/-- The candidate would hold a seat of Vice-President under čl. 83 if they belonged to people `p`: `p` is one of the other
two, the candidate has the most votes in it, and st. 3 does not bar a further term. Čl. 80 st. 5 ('dva potpredsjednika iz
različitih konstitutivnih naroda') makes it one seat for each of the two peoples. -/
def SeatAs (s : Situation) (p : People) : Prop :=
  p ≠ s.presidentPeople ∧ s.bestRival p < s.votes ∧ s.termsInARow < 2

/-- The candidate wins a seat under čl. 83 as the person they are. -/
def Wins (s : Situation) : Prop := ∃ p, s.affiliation = .constituent p ∧ SeatAs s p

/-- Čl. 83 st. 4: "… za predsjednika izabran kandidat koji ostvari najveći broj glasova, a za potpredsjednike su izabrani
kandidati iz druga dva konstitutivna naroda koji imaju najveći broj glasova iza izabranog predsjednika Republike." It
governs every candidate of the list behind the elected President. Whoever meets it is elected, and nobody else is: there are
two seats, and they go to these two. -/
def vicePresidents : Norm Situation Conduct :=
  { source := rsSource
    scope := fun s => s.votes < s.presidentVotes
    deontic := .duty fun s c => c.declaredVicePresident = true ↔ Wins s }

/-- Izborni zakon čl. 1.4 st. 1: "Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo
da glasa i da bude biran …, u skladu s odredbama ovog zakona"; st. 2: entry in the Central Voters' Register. This is the
'pravo utvrđeno zakonom' of the Protocol (U 14/12, § 62). -/
def RightToBeElected (s : Situation) : Prop :=
  s.citizenOfBiH = true ∧ 18 ≤ s.age ∧ s.inVotersRegister = true

/-- The authority refuses the candidate the seat, and the ground is their national affiliation: with the same votes they
would hold it as a member of one of the other two peoples. -/
def RefusedForOrigin (s : Situation) (c : Conduct) : Prop :=
  c.declaredVicePresident = false ∧ ∃ p, SeatAs s p

/-- Whether that refusal is discrimination. -/
def discrimination : OpenTerm Situation :=
  { term := "diskriminacije"
    source := protocolSource
    decidedBy := "the Constitutional Court of BiH; the European Court of Human Rights"
    why := "A difference is discrimination only without an objective and reasonable justification, which the Protocol leaves to be weighed." }

/-- Čl. 1 st. 1: "Uživanje svih prava utvrđenih zakonom osigurano je bez diskriminacije po bilo kojem osnovu kao što je …
nacionalno ili socijalno porijeklo, veza sa nekom nacionalnom manjinom, … ili drugi status."; st. 2: "Nikog nijedan organ
vlasti ne smije diskriminirati ni po kojem osnovu, kao što je navedeno u stavu 1."

`outranks`: Constitution of BiH čl. II st. 2 ("direktno se primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad
svim ostalim zakonima") and čl. III st. 3 tač. b, which puts out of force "ustavne i zkonske odredbe entiteta koje mu nisu
saglasne". `conflict` does not use it. -/
def noDiscrimination : Norm Situation Conduct :=
  { source := protocolSource
    scope := RightToBeElected
    outranks := fun src => src.jurisdiction = .rs
    deontic := .duty fun s c => ¬ (RefusedForOrigin s c ∧ discrimination.Holds s) }

/-- A Serb is elected President with 300 000 votes. The candidate, a citizen of 40 who declared as one of the Others, is
second with 200 000. The best Bosniak has 50 000, the best Croat 20 000, the next Serb 100 000. -/
def witness : Situation :=
  { affiliation := .others, votes := 200000, presidentVotes := 300000, presidentPeople := .serb
    bestRival := fun | .serb => 100000 | .bosniak => 50000 | .croat => 20000
    termsInARow := 0, citizenOfBiH := true, age := 40, inVotersRegister := true }

theorem others_never_win {s : Situation} (h : s.affiliation = .others) : ¬ Wins s := by
  intro ⟨p, hp, _⟩
  rw [h] at hp; cases hp

theorem witness_seat_as_bosniak : SeatAs witness .bosniak :=
  ⟨by decide, by decide, by decide⟩

theorem vicePresidents_applies : vicePresidents.applies witness :=
  Norm.applies_of_no_exceptions rfl (by show 200000 < 300000; decide)

theorem noDiscrimination_applies : noDiscrimination.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩

theorem unsettled : ¬ Settled vicePresidents noDiscrimination ∧ ¬ Settled noDiscrimination vicePresidents :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3771.** The runner-up has more votes than anyone but the President and would be Vice-President as a Bosniak or a
Croat. Čl. 83 st. 4 forbids to declare them elected, because they are one of the Others; the Protocol forbids to refuse them
on that ground, if the refusal is discrimination. No conduct meets both, and no reconciling rule orders a constitution of
an entity and a treaty that binds in the whole state. -/
theorem conflict (h : discrimination.Holds witness) : GenuineConflict vicePresidents noDiscrimination := by
  refine ⟨witness, ⟨vicePresidents_applies, noDiscrimination_applies, ?_⟩, unsettled⟩
  intro ⟨d⟩ ⟨h83, hp⟩
  cases d with
  | true => exact others_never_win rfl (h83.1 rfl)
  | false => exact hp ⟨⟨rfl, .bosniak, witness_seat_as_bosniak⟩, h⟩

/-- The Protocol is the norm to apply. That does not cure the paragraph of the Constitution of Republika Srpska. -/
theorem protocol_prevails : Prevails noDiscrimination vicePresidents witness := by
  refine ⟨noDiscrimination_applies, vicePresidents_applies,
    ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: where the difference has a sufficient reason, nothing collides. -/
theorem no_collision_if_justified {s : Situation} (h : ¬ discrimination.Holds s) :
    ¬ Collide vicePresidents noDiscrimination s := by
  intro ⟨_, _, hc⟩
  by_cases hw : Wins s
  · exact hc ⟨true⟩ ⟨⟨fun _ => hw, fun _ => rfl⟩, fun hd => h hd.2⟩
  · exact hc ⟨false⟩ ⟨⟨fun hf => (by cases hf), fun hw' => absurd hw' hw⟩, fun hd => h hd.2⟩

/-- Control: a candidate who wins a seat under čl. 83 raises no collision. -/
theorem no_collision_if_wins {s : Situation} (h : Wins s) : ¬ Collide vicePresidents noDiscrimination s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨true⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, fun hd => by cases hd.1.1⟩

/-- The other reading of 'prava utvrđena zakonom': only the right as the election law bounds it, which gives these offices
to the constituent peoples (Izborni zakon čl. 12.3), so to those who win a seat there. -/
def noDiscriminationWithinLaw : Norm Situation Conduct :=
  { noDiscrimination with scope := fun s => RightToBeElected s ∧ Wins s }

/-- Control: on that reading nothing collides. St. 2 has no such limit, and U 14/12 (§§ 62, 65) takes čl. 1.4 as the right. -/
theorem no_conflict_if_right_within_law : ¬ GenuineConflict vicePresidents noDiscriminationWithinLaw := by
  intro ⟨_, ⟨ha, hb, hc⟩, _⟩
  exact no_collision_if_wins hb.1.2 ⟨ha, Norm.applies_of_no_exceptions rfl hb.1.1, hc⟩

/-- The reading of čl. 49 st. 3 of the Constitution of RS ("U slučaju različitosti u odredbama o pravima i slobodama između
Ustava Republike Srpske i Ustava Bosne i Hercegovine, primjenjuju se one odredbe koje su za pojedinca povoljnije") as a clause
by which čl. 83 gives way to the Protocol. Not taken: čl. 83 stands in the part on the organization of the Republic and is no
provision 'o pravima i slobodama', and the clause names the Constitution of BiH, not the Protocol. -/
def vicePresidentsYielding : Norm Situation Conduct :=
  { vicePresidents with yields := fun src => src.act = protocolSource.act }

/-- Control: on that reading the pair is settled for the Protocol. -/
theorem settled_if_more_favourable_clause : Settled noDiscrimination vicePresidentsYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3771CrossCheck
