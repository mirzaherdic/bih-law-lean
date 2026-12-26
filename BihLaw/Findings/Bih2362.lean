import BihLaw.Defeasible

/-!
# BIH-2362: allegations and evidence against a judge in disciplinary proceedings: made known to the judge (Zakon o VSTV čl. 68 tač. a) vs secret for everyone but the Council (čl. 71 st. 1)

Formalized in MH-1783.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24; both articles are of 25/04):
* čl. 68: 'U toku trajanja disciplinskog postupka, sudija ili tužilac protiv kojeg se vodi postupak ima sljedeća prava …: (a) pravo da na propisan način bude upoznat s navodima o
  disciplinskom prekršaju i dokazima koji ukazuju na te navode …'. The proceedings begin with the action the Office of the Disciplinary Counsel files (čl. 67 st. 1).
* čl. 71 st. 1: 'Pritužba ili dopis koji zaprimi Ured disciplinskog tužioca u kojem se navode povrede dužnosti od strane sudija ili tužilaca, kao i informacije prikupljene tokom istrage
  predstavljaju tajnu, izuzev za Vijeće, po njegovom zahtjevu.'

**Overlap.** What the Office gathers in its investigation (čl. 66) is what it later proves the offence with. Čl. 71 names one exception, the Council, and no end of the secrecy; čl. 70 st. 1, on
steps taken before the action, is lifted by a waiver of the judge, čl. 71 is not.

**Priority.** One act, no clause. The conditions cross: čl. 68 also covers evidence that comes from elsewhere (obtained by the commission at the hearing, or public), čl. 71 also the
time before the action and what is never used as evidence. *Lex specialis* does not order them.

**Readings on which nothing collides, not taken** because the act does not write them:
* čl. 71 ends with the filing of the action, as čl. 70 st. 1 does (`apart_if_secrecy_ends`);
* the judge concerned is outside čl. 71, which is aimed at outsiders (`apart_if_judge_excepted`). The fairness čl. 68 demands and the public hearing of its tač. b speak for it.
Both are the likely practice, so the finding is one of drafting.

'Na propisan način' leaves the manner to the rules of procedure; it does not let them refuse the knowledge itself, which they must guarantee (čl. 68).
-/

namespace BihLaw.Findings.Bih2362

open BihLaw

/-- An item that bears on allegations against a judge or prosecutor. -/
structure Item where
  /-- the complaint, or information collected in the Office's investigation (čl. 71 st. 1) -/
  fromInvestigation : Bool
  /-- the action is filed and the proceedings are under way (čl. 67 st. 1, čl. 68) -/
  proceedings : Bool
  /-- it holds the allegations, or evidence that points to them (čl. 68 tač. a) -/
  allegationOrEvidence : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- Čl. 68 tač. a (quoted above). Conditions: the proceedings are under way; the item is an allegation or evidence for it. Conduct: the item is made known to the judge
(`true`). Compliant: it is. -/
def madeKnown : Norm Item Bool :=
  { source := law "čl. 68 tač. a"
    scope := fun i => i.proceedings = true ∧ i.allegationOrEvidence = true
    deontic := .duty fun _ c => c = true }

/-- Čl. 71 st. 1 (quoted above). Condition: the complaint or information collected in the investigation. Compliant: it is not made known to the judge, who is not the Council. -/
def secret : Norm Item Bool :=
  { source := law "čl. 71 st. 1"
    scope := fun i => i.fromInvestigation = true
    deontic := .duty fun _ c => c = false }

/-- A witness statement taken in the investigation, on which the filed action rests. -/
def statement : Item := ⟨true, true, true⟩

/-- Witness: `statement`. The judge has a right to know it; čl. 71 keeps it secret for all but the Council. -/
theorem conflict : GenuineConflict madeKnown secret :=
  ⟨statement, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = true from h1).symm.trans (show c = false from h2))⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨true, false, true⟩) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 71 on a reading not taken: the secrecy ends when the action is filed. -/
def secretUntilAction : Norm Item Bool :=
  { secret with scope := fun i => i.fromInvestigation = true ∧ i.proceedings = false }

theorem apart_if_secrecy_ends (i : Item) : ¬ Collide madeKnown secretUntilAction i :=
  fun ⟨h1, h2, _⟩ => Bool.noConfusion (h1.1.1.symm.trans h2.1.2)

/-- Čl. 71 on a reading not taken: čl. 68 takes the judge concerned out of it. -/
def secretForOutsiders : Norm Item Bool :=
  { secret with exceptions := [⟨law "čl. 68 tač. a", madeKnown.scope⟩] }

theorem apart_if_judge_excepted (i : Item) : ¬ Collide madeKnown secretForOutsiders i :=
  fun ⟨h1, h2, _⟩ => h2.2 _ (List.mem_singleton.mpr rfl) h1.1

end BihLaw.Findings.Bih2362
