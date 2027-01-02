import BihLaw.Defeasible

/-!
# BIH-3063 (rejected): an approved residence filed for at a mission: taken over in person or by a representative (state Zakon o strancima čl. 83 st. 3) vs the decision delivered with the foreigner personally present (rulebook on foreigners čl. 77 st. 2)

Decided in MH-2121.

**The law**, čl. 83 st. 3: 'Ako je zahtjev uvažen, strancu se izdaje obavještenje o uvaženom zahtjevu i dozvola privremenog boravka, koju stranac preuzima lično ili putem punomoćnika, odnosno zakonski zastupnik za poslovno nesposobno lice, u organizacionoj jedinici Službe ili DKP-u BiH.'

**The rulebook**, čl. 77. St. 1 (as replaced by 57/24 čl. 30): 'Ako je zahtjev za odobrenje boravka uvažen, odluku i dozvolu boravka, stranac preuzima lično ili putem punomoćnika, odnosno zakonskog zastupnika za poslovno nesposobnog stranca, u organizacionoj jedinici Službe ili DKP BiH.'
St. 2: 'Ako je zahtjev predat izvan BiH putem DKP-a BiH odluka po zahtjevu dostavlja se uz lično prisutstvo stranca u službenim prostorijama DKP-a BiH.' St. 3: 'Ukoliko nisu ispunjeni uslovi za ličnu dostavu odluke, dostava se vrši u skladu sa članom (4) Zakona.'

**Why nothing collides.** The law speaks only of approved applications. For these the rulebook has a rule of its own, st. 1, which repeats the law's and names the mission and the representative. St. 2 is then left with the other decisions on applications filed abroad: refusal, rejection, discontinuation. An inference
from the two paragraphs, with these signs:
* the mission in st. 1 is above all the place for those who applied there; if st. 2 took them out, 'ili DKP BiH' would be left with hardly anybody;
* st. 1 speaks of taking over ('preuzima') the decision and the permit, st. 2 of serving ('dostavlja se') a decision and names no permit;
* st. 3 drops the personal presence where its conditions are not met and sends to čl. 4 of the law, so to the law on administrative procedure, by which service on a representative counts as service on the party (čl. 76 st. 3).

**The reading not taken**: 'odluka po zahtjevu' is every decision, the approval too, and st. 2 stands beside st. 1. Then a representative at the mission is allowed by the law and shut out by the rulebook, and the conflict would be genuine (`conflict_if_every_decision`).
-/

namespace BihLaw.Findings.Bih3063

open BihLaw

/-- A decision on an application for temporary residence. -/
structure Decision where
  /-- the application is approved ('uvažen') -/
  approved : Bool
  /-- it was filed abroad through a mission (DKP) -/
  filedAtMission : Bool
  deriving Repr

/-- Who comes to the mission for the decision. -/
inductive Comes where
  | foreigner
  /-- a representative with a power of attorney -/
  | representative
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- Law čl. 83 st. 3 (quoted above): with the application approved, the foreigner or a representative takes over the notice and the permit. -/
def takeOver : Norm Decision Comes :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 83 st. 3" }
    scope := fun s => s.approved = true
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 77 st. 1 (quoted above): approved applications have their own rule. -/
def approvedCase : Exception Decision :=
  { source := rulebook "čl. 77 st. 1", holds := fun s => s.approved = true }

/-- Rulebook čl. 77 st. 2 (quoted above), beside st. 1: a decision on an application filed through a mission is delivered with the foreigner present. -/
def personallyPresent : Norm Decision Comes :=
  { source := rulebook "čl. 77 st. 2"
    scope := fun s => s.filedAtMission = true
    exceptions := [approvedCase]
    deontic := .duty fun _ c => c = .foreigner }

/-- Where the law lets a representative come, st. 1 of the rulebook governs and not st. 2. -/
theorem no_collision (s : Decision) : ¬ Collide takeOver personallyPresent s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

theorem not_genuine : ¬ GenuineConflict takeOver personallyPresent :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- St. 2 keeps cases of its own: a refusal on an application filed through a mission. -/
theorem keeps_its_field : personallyPresent.applies ⟨false, true⟩ :=
  ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact Bool.noConfusion⟩

/-- The reading not taken: st. 2 governs every decision, the approval too. -/
def presentForEvery : Norm Decision Comes := { personallyPresent with exceptions := [] }

/-- Control: on that reading the foreigner whose application was approved and who sends a representative to the mission is allowed to by the law and not by the rulebook. -/
theorem conflict_if_every_decision : GenuineConflict takeOver presentForEvery :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .representative, trivial, fun h => Comes.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3063
