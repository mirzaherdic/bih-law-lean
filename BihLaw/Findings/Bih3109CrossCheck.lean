import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3109, cross-check (MH-2747)

Second formalization, written from the claim and the articles in `corpus/` without opening the first one.

The canton's ministry of education adopted on 4 May 2020 a rulebook that allows online checking and grading in primary schools during a disaster, and wrote that it enters into force that
day. The issue of the canton's gazette that carries it is dated 3 July 2020. The Constitution of the canton lets no
cantonal regulation enter into force before it is published there.
-/

namespace BihLaw.Findings.Bih3109CrossCheck

open BihLaw.Temporal

/-- Who made a regulation. The canton's own bodies are the first three (Constitution of the canton čl. 41 st. 1 tač. c,
čl. 53, čl. 56 st. 1 tač. d); a municipality's regulations have their own rule (čl. 78). -/
inductive Issuer where
  | assembly
  | government
  | minister
  | municipality
  deriving DecidableEq

/-- Which regulation it is: the rulebook printed in 7/20, or any other. -/
inductive Regulation where
  | rulebook720
  | other
  deriving DecidableEq

/-- A regulation whose entry into force is in question. -/
structure Situation where
  regulation : Regulation
  issuer : Issuer
  /-- The day it was adopted ('donošenje'). -/
  adopted : Date
  /-- The day it was published in the official gazette of the canton. -/
  published : Date

/-- The conduct: the day from which the regulation is treated as in force. -/
abbrev InForceFrom := Date

/-- 'Kantonalni propisi': regulations of the canton's bodies, a minister's among them. Čl. 56 st. 1 tač. d of the
Constitution of the canton itself calls what a minister makes 'propisi' ('davanje uputstava, instrukcija, naredbi i
donošenje propisa u cilju omogućavanja izvršavanja zakona iz nadležnosti njegovog ministarstva'), and čl. 34 does not
say 'zakoni', as čl. V.7 st. 7 of the Constitution of the Federation does. -/
def Issuer.cantonal : Issuer → Prop
  | .municipality => False
  | _ => True

/-- 7/20 čl. 2: "Ovaj Pravilnik stupa na snagu danom donošenja i bit će objavljen u „Službenim novinama Kantona Središnja Bosna“."

Condition: it is this rulebook, an act of the canton's minister. The duty: it is in force from the day of its adoption. The
second half orders the publication and gives it no part in the entry into force. -/
def rulebook : Norm Situation InForceFrom where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .bylaw
    act := "Pravilnik o dopunama Pravilnika o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 7/20"
    article := "čl. 2" }
  enacted := 20200504
  scope := fun s => s.regulation = .rulebook720 ∧ s.issuer = .minister
  deontic := .duty fun s d => d = s.adopted

/-- Ustav Srednjobosanskog kantona čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne
prije nego što budu objavljeni u službenim novinama Kantona."

Condition: a cantonal regulation. The duty: not in force before the day of publication; that day itself is allowed. The
opening words leave the day to the regulation, but only within the limit after 'ali', so they are no clause by which the
Constitution yields to it. St. 2 (publication 'mogu se objavljivati' also in the Federation's gazette) does not replace the
canton's gazette, which st. 1 names. The article has no exception for urgent reasons; čl. 92 st. 3 is about the Constitution
only. In force since 28 March 1996 (čl. 92 st. 3); no amendment changed čl. 34. -/
def constitution : Norm Situation InForceFrom where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := "čl. 34 st. 1" }
  enacted := 19960328
  scope := fun s => s.issuer.cantonal
  deontic := .duty fun s d => s.published ≤ d

/-- The rulebook as it was made: adopted on 4 May 2020, published on 3 July 2020. -/
def witness : Situation where
  regulation := .rulebook720
  issuer := .minister
  adopted := ⟨2020, 5, 4⟩
  published := ⟨2020, 7, 3⟩

set_option maxRecDepth 4000 in
/-- The two days are real dates, 60 days apart. -/
theorem witness_dates :
    witness.adopted.Valid ∧ witness.published.Valid ∧ witness.adopted.addDays 60 = witness.published := by
  decide

/-- The two collide wherever this rulebook is published after the day of its adoption. -/
theorem collide_of_later_publication {s : Situation} (hr : s.regulation = .rulebook720)
    (hi : s.issuer = .minister) (hp : ¬ s.published ≤ s.adopted) : Collide rulebook constitution s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hi⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show s.issuer.cantonal
    rw [hi]; trivial
  · intro d ⟨h1, h2⟩
    have h1' : d = s.adopted := h1
    subst h1'
    exact hp h2

/-- **The conflict.** The witness is the rulebook itself, adopted on 4 May 2020 and published on 3 July 2020. It is the act whose
čl. 2 speaks, and a regulation of the canton's minister, so čl. 34 st. 1 of the Constitution governs it too. By its own
words it is in force from the day of adoption; by the Constitution not before the gazette came out, 60 days later. No
day is both. A bylaw against the constitution of its canton: only *lex superior* orders them, and it does not settle. -/
theorem conflict : GenuineConflict rulebook constitution :=
  ⟨witness, collide_of_later_publication rfl rfl (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Which one to apply: the Constitution. -/
theorem constitution_prevails : Prevails constitution rulebook witness :=
  (superior_beats_posterior (a := constitution) (b := rulebook) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions (s := witness) rfl (show Issuer.minister.cantonal from trivial)) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-- Control: published on the day it is adopted (or before), the rulebook can keep both articles. The clash comes from the late
publication, not from the words 'danom donošenja' alone. -/
theorem no_collision_if_published_that_day {s : Situation} (h : s.published ≤ s.adopted) :
    ¬ Collide rulebook constitution s :=
  fun hc => hc.2.2 s.adopted ⟨rfl, h⟩

/-- Čl. 34 st. 1 read only for what the Assembly makes, because it stands in the part on the Assembly. Not the reading taken:
the words are 'kantonalni propisi' without a limit, and čl. 56 calls a minister's acts 'propisi'. -/
def constitutionAssemblyOnly : Norm Situation InForceFrom :=
  { constitution with scope := fun s => s.issuer = .assembly }

/-- Control: on that reading nothing collides, so the finding rests on 'kantonalni propisi' covering a minister's rulebook. -/
theorem not_genuine_if_assembly_only : ¬ GenuineConflict rulebook constitutionAssemblyOnly := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.issuer = .minister := ha.1.2
  have h2 : s.issuer = .assembly := hb.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3109CrossCheck
