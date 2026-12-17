import BihLaw.Defects

/-!
# BIH-0441: a local self-government unit a party "ako ispunjava neki od uvjeta iz stava 4. ovog člana", the paragraph that says so

Federation of BiH, Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in
`corpus/`, no official consolidated text), čl. 56 st. 4: "Strankom u postupku smatra se i jedinica lokalne
samouprave, ako ispunjava neki od uvjeta iz stava 4. ovog člana." In 2/06 this was st. 5, and "stava 4." named the
list of parties ("Strankama u postupku … smatraju se: pravno i/ili fizičko lice na čiji zahtjev se vodi postupak …,
vlasnik nekretnine i nosilac drugih stvarnih prava na nekretnini …, kao i vlasnik i nosilac drugih stvarnih prava na
nekretnini koja neposredno graniči …"). 4/10 čl. 27 deleted st. 2 ("Ako Ministarstvo prilikom …") and renumbered
("Dosadašnji st. 3. do 8. postaju st. 2. do 7."), leaving the references as they were. Since then the list of
parties is st. 3, and "stava 4." is the local unit's own paragraph.

**The reading.** "neki od uvjeta iz stava N." is one of the conditions paragraph N lists: the relations to the
procedure or to the property that make someone a party (`Reading.listed`). St. 4 lists none; its only words of
condition are the reference itself, and a condition that is met only by meeting itself has no case to start from
(read inductively, the circle is empty). So the rule makes no local unit a party. On another reading the subject of
st. 4, "jedinica lokalne samouprave", is itself a condition "iz stava 4." (`Reading.subjectAsCondition`), and then
every local unit is a party (`subjectReading_live`), a reading that makes the proviso "ako ispunjava …" say nothing.
Read as the drafters meant ("stava 3."), the rule lives (`repaired_live`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0441

open BihLaw

/-- The paragraphs of čl. 56 (as renumbered by 4/10 čl. 27). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7
  deriving DecidableEq

/-- The conditions a paragraph of čl. 56 can list: the relations that make someone a party, as st. 3 words them,
and (on the second reading only) being a local self-government unit, the subject of st. 4. -/
inductive Condition where
  /-- "pravno i/ili fizičko lice na čiji zahtjev se vodi postupak izdavanja odobrenja za građenje" -/
  | applicant
  /-- "vlasnik nekretnine … za koju se izdaje dozvola" -/
  | owner
  /-- "nosilac drugih stvarnih prava na nekretnini za koju se izdaje dozvola" -/
  | rightHolder
  /-- "vlasnik … na nekretnini koja neposredno graniči sa nekretninom za koju se izdaje odobrenje za građenje" -/
  | neighbourOwner
  /-- "nosilac drugih stvarnih prava na nekretnini koja neposredno graniči …" -/
  | neighbourRightHolder
  /-- "jedinica lokalne samouprave" (the subject of st. 4) -/
  | localUnit
  deriving DecidableEq

/-- What "uvjeti iz stava N." covers. -/
inductive Reading where
  /-- the conditions the paragraph lists (the finding's reading) -/
  | listed
  /-- the paragraph's subject counts as one of its conditions -/
  | subjectAsCondition
  deriving DecidableEq

/-- Which conditions each paragraph of čl. 56 states:
* st. 1 (the Ministry checks the main design against the urban planning consent or location information), st. 2
  ("Prije izdavanja odobrenja za građenje Ministarstvo je dužno strankama u postupku omogućiti uvid u glavni
  projekt."), st. 5–7 (the public call, its time limits, the costs) state no condition of party status;
* st. 3 lists the applicant, the owner and the holders of other real rights on the plot, and the owner and holders
  of other real rights on a neighbouring plot;
* st. 4 states none but the reference "neki od uvjeta iz stava 4."; on the second reading its subject, the local
  self-government unit, counts as one. -/
def States : Reading → Paragraph → Condition → Prop
  | _, .st3, c => c = .applicant ∨ c = .owner ∨ c = .rightHolder ∨ c = .neighbourOwner ∨ c = .neighbourRightHolder
  | .subjectAsCondition, .st4, c => c = .localUnit
  | _, _, _ => False

/-- A building-permit procedure before the Federal Ministry and a body whose party status is asked: whether it is a
local self-government unit, and which of the conditions it meets. -/
structure Situation where
  /-- "jedinica lokalne samouprave" -/
  localUnit : Bool
  /-- the conditions the body meets (`localUnit` is met exactly by a local unit) -/
  meets : Condition → Bool
  meets_localUnit : meets .localUnit = localUnit

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- čl. 56 st. 4 (quoted above), with "stava `p`." read on reading `r`.

Conditions encoded: the body is a local self-government unit, and it meets one of the conditions paragraph `p`
states ("ako ispunjava neki od uvjeta iz stava 4."). No exception is written elsewhere. Conduct: whether the body
takes part in the procedure as a party (a status rule, written as a permission). -/
def partyAt (r : Reading) (p : Paragraph) : Norm Situation Bool :=
  { source := src "čl. 56 st. 4",
    enacted := 20060126,
    scope := fun s => s.localUnit = true ∧ ∃ c, States r p c ∧ s.meets c = true,
    deontic := .permission fun _ _ => True }

/-- The article as written, on the finding's reading. -/
def party : Norm Situation Bool := partyAt .listed .st4

/-- St. 4 lists no condition, so the condition of the rule holds in no situation. -/
theorem defect : DeadRule party := by
  intro s ⟨_, c, hc, _⟩
  simp [party, partyAt, States] at hc

/-- A local unit that owns the plot for which the permit is sought. -/
def owningUnit : Situation :=
  { localUnit := true, meets := fun c => c = .owner || c = .localUnit, meets_localUnit := rfl }

/-- Control: read with "stava 3." (the paragraph the reference named as st. 4 before 4/10 renumbered it), the rule
is live: a local unit that owns the plot. -/
theorem repaired_live : ¬ DeadRule (partyAt .listed .st3) :=
  not_deadRule_of_scope (s := owningUnit) ⟨rfl, .owner, by simp [States], rfl⟩

/-- Control: if the subject of st. 4 counts as one of its conditions, every local unit meets it and the rule is
live. -/
theorem subjectReading_live : ¬ DeadRule (partyAt .subjectAsCondition .st4) :=
  not_deadRule_of_scope (s := owningUnit) ⟨rfl, .localUnit, rfl, rfl⟩

end BihLaw.Findings.Bih0441
