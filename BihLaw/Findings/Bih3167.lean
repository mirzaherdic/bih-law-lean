import BihLaw.Defeasible

/-!
# BIH-3167: civil servant given a confirmed unlawful order to treat someone worse because of age: bound to carry it out (state Zakon o državnoj službi čl. 14 st. 2 tač. c) vs may not discriminate (state Zakon o zabrani diskriminacije čl. 2 st. 2, čl. 4 st. 5)

Formalized in MH-2190.

**The civil service law** ("ZDS"), čl. 14 st. 2: 'Ako državni službenik primi naredbu za koju se pretpostavlja da je nezakonita, postupa na slijedeći način: a) skreće pažnju izdavaocu naredbe
na njenu nezakonitost; b) ako izdavalac naredbe ponovi naredbu, državni službenik zatražit će pismenu potvrdu …; c) ako je naredba potvrđena, državni službenik obavještava o naredbi
neposredno nadređenog izdavaocu naredbe i prinuđen je da je izvrši, osim ako naredba ne predstavlja krivično djelo. U tom slučaju, državni službenik odbija da je izvrši …'
St. 2 is from the law as adopted in 19/02 (published 25. 7. 2002); 18/24 changed st. 1 only.

**The discrimination law** ("ZZD", 59/09, published 28. 7. 2009; čl. 2 and 4 in part rewritten by 66/16):
* čl. 2 st. 1: discrimination is 'svako različito postupanje … utemeljeno na stvarnim ili pretpostavljenim osnovama', among them 'starosna dob';
* čl. 2 st. 2: 'Zabrana diskriminacije primjenjuje se na sve javne organe kao i na sva fizička ili pravna lica, i u javnom i u privatnom sektoru, u svim oblastima';
* čl. 4 st. 5: 'Izdavanje naloga drugima za vršenje diskriminacije i pomaganje drugima prilikom diskriminacije … smatra se oblikom diskriminacije.' The natural person is fined (čl. 19 st. 3).

**The order must be no criminal offence**, or the exception of tač. c applies (`no_collision_if_offence`). The Krivični zakon BiH was read for this (3/03 with amendments, `corpus/state`):
* čl. 145 st. 1 (violation of equality by an official) lists the grounds: race, colour, national or ethnic origin, religion, political or other belief, sex, sexual orientation, language,
  education, social status, social origin. Age and disability are not among them. Its second half ('ili kojem drugom položaju daje pojedincima neopravdane povlastice ili pogodnosti') is
  about privileges given to individuals.
* čl. 145 st. 3 punishes whoever restricts the right to employment under equal conditions, on any ground. So the order named in the candidate, to put job applications of persons over 50
  aside, may well be an offence. The witness here is another one.
* čl. 220 (abuse of office) asks for a benefit, a damage or a grave violation of another's right.
The witness: the servant answers questions of parties about their cases by telephone. The superior orders that parties over 65 are not to be answered and are to ask in writing; everybody else is
answered as before. Nobody is given more than the ordinary service, no time limit or right in the case is lost, no ground is named.

**Čl. 5 of the ZZD** excepts 'zakonske mjere i radnje' with an objective and reasonable justification and a list of measures. The exception is written here wider than it is: every measure
that rests on a law is taken out, justified or not. The order in the witness rests on none, so no open term is needed.

**Priority.** One legal order, one rank. The ban speaks to every person in every field (čl. 2 st. 2), so čl. 14 st. 2, for a servant with a confirmed order, is the narrower rule; it is also the
earlier one. *Specialis* and *posterior* point opposite ways. ZZD čl. 24 st. 1 puts that law first only 'u postupcima po ovom zakonu'; when the order is given there is no proceeding, so
the clause is not in the norm. With it the rules would still disagree (`genuine_with_clause`).

**The reading on which the pair is settled.** If the ban is taken as a rule for discriminatory acts only, the conditions cross and the later ZZD prevails (`settled_if_ban_only_for_such_orders`).
Čl. 18 of the ZZD, which forbids any reprisal against persons who 'odbila nalog za diskriminatornim postupanjem', supports a right to refuse, and ZDS čl. 54 st. 2 tač. e makes only the refusal
of lawful orders ('zakonitih naređenja') a breach. Neither says that the servant need not carry the order out, against 'prinuđen je da je izvrši'. The words of čl. 2 st. 2 are the ground
for the reading taken. The doubt is written in the finding.
-/

namespace BihLaw.Findings.Bih3167

/-- An act a person is about to do; for a civil servant, one a superior ordered. -/
structure Act where
  /-- 'državni službenik' of an institution of BiH -/
  servant : Bool
  /-- the act was ordered, and the order is presumed unlawful -/
  presumedUnlawfulOrder : Bool
  /-- the servant warned the issuer (tač. a), who repeated the order and confirmed it in writing (tač. b, c) -/
  confirmed : Bool
  /-- 'naredba … predstavlja krivično djelo' -/
  criminalOffence : Bool
  /-- the act treats a person worse on a ground of ZZD čl. 2 st. 1 -/
  discriminatory : Bool
  /-- the difference rests on a law ('zakonske mjere i radnje', ZZD čl. 5) -/
  restsOnLaw : Bool
  deriving Repr

/-- Whether the person does the act. -/
abbrev Done := Bool

def zdsSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

def zzdSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article }

/-- ZDS čl. 14 st. 2 tač. c (quoted above). Conditions: a civil servant, an order presumed unlawful, the warning and the written confirmation. Exception: a criminal offence.
Compliant: the order is carried out. -/
def carryOut : Norm Act Done :=
  { source := zdsSource "čl. 14 st. 2 tač. c"
    enacted := 20020802
    scope := fun s => s.servant = true ∧ s.presumedUnlawfulOrder = true ∧ s.confirmed = true
    exceptions := [{ source := zdsSource "čl. 14 st. 2 tač. c", holds := fun s => s.criminalOffence = true }]
    deontic := .duty fun _ c => c = true }

/-- ZZD čl. 5, written wider than its words (see above). -/
def restsOnLawException : Exception Act :=
  { source := zzdSource "čl. 5", holds := fun s => s.restsOnLaw = true }

/-- ZZD čl. 2 st. 2 with čl. 2 st. 1 and čl. 4 st. 5 (quoted above). Conditions: none, the ban applies to all persons in all fields. Compliant: no discriminatory act. Dated by 59/09;
66/16 is later still. -/
def ban : Norm Act Done :=
  { source := zzdSource "čl. 2 st. 2, čl. 4 st. 5"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [restsOnLawException]
    deontic := .duty fun s c => s.discriminatory = true → c = false }

/-- The order not to answer parties over 65 by telephone. -/
def witness : Act := ⟨true, true, true, false, true, false⟩

theorem collide : Collide carryOut ban witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨trivial, ?_⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact Bool.noConfusion
  · intro e he
    rw [List.mem_singleton.1 he]
    exact Bool.noConfusion
  · intro c h
    exact Bool.noConfusion (h.1.symm.trans (h.2 rfl))

theorem special : PrevailsBy .specialis carryOut ban :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨false, false, false, false, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩

/-- The witness in words: a servant is ordered not to answer parties over 65 by telephone, warns that this is unlawful, and gets the order repeated and confirmed in writing. The next superior is
informed and does nothing. The order is no criminal offence, so čl. 14 st. 2 tač. c forces the servant to carry it out. It treats people worse because of their age and rests on no law, so
the discrimination law forbids the servant to do it. The special law is the earlier one. -/
theorem conflict : GenuineConflict carryOut ban :=
  have hu := unsettled_specialis_posterior special (b := ban) ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, collide, hu.1, hu.2⟩

/-! ## Controls -/

/-- An order that is a criminal offence must be refused: nothing collides. -/
theorem no_collision_if_offence (s : Act) (h : s.criminalOffence = true) : ¬ Collide carryOut ban s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- With the clause of ZZD čl. 24 st. 1 at full strength the rules still disagree. -/
theorem genuine_with_clause : GenuineConflict carryOut { ban with overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije" } :=
  have hu := unsettled_specialis_posterior (a := carryOut) (b := { ban with overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije" })
    special ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, collide, hu.1, hu.2⟩

/-- The ban as a rule for discriminatory acts only. -/
def narrowBan : Norm Act Done :=
  { ban with scope := fun s => s.discriminatory = true, deontic := .duty fun _ c => c = false }

/-- On that reading the conditions cross and the later discrimination law prevails. -/
theorem settled_if_ban_only_for_such_orders : Settled narrowBan carryOut := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact not_moreSpecific_of (a := carryOut) (b := narrowBan) (t := ⟨true, true, true, false, false, false⟩) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

end BihLaw.Findings.Bih3167
