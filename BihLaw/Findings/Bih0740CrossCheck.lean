import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0740, cross-check (MH-1124)

Second formalization, written without reading `BihLaw.Findings.Bih0740` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1124 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The texts.** OZVO čl. 41 st. 2: "Status redovnog studenta prestaje i kada redovni student dva puta obnovi istu
studijsku godinu i ne stekne uslove za upis u višu godinu studija." ZVO čl. 119 st. 2 says the same; st. 3: "Лице које
је изгубило статус редовног студента на јавној високошколској установи из разлога утврђеног у ставу (2) овог члана, може
на захтјев наставити започети студиј у статусу редовног студента који се сам финансира." That is full-time status in
the state's sense too: ZVO čl. 2 st. 1 tač. у "Редован студент је студент који се финансира из Буџета Кантона или се
самостално финансира, …". OZVO does not tie the status to who pays.

**Two readings of 'prestaje'.** OZVO does not say what follows the end of the status.
* *Lasting*: the person does not go on with the same study as a full-time student. Otherwise the rule has no
  effect: the same person continues the same study in the same status, on a mere request. Then the canton's
  permission collides (`conflict`).
* *Event only*: the status ends, and whether it can be acquired again is a question OZVO does not regulate, left to
  the canton by čl. 63 st. 2 ("Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se
  zakonima na nivou Republike Srpske i kantona"). ZVO keeps the end (st. 2) and speaks of a person who "изгубило"
  the status and "поново стекне" it (st. 6). Then nothing collides (`no_collide_event_only`).
-/

namespace BihLaw.Findings.Bih0740CrossCheck

open BihLaw

/-- A person enrolled at a higher education institution, at the end of a study year. -/
structure Situation where
  /-- "на јавној високошколској установи" of Bosansko-podrinjski kanton Goražde -/
  publicInCanton : Bool
  /-- a theological institution (OZVO čl. 65) -/
  theological : Bool
  /-- "redovni student" up to now -/
  fullTime : Bool
  /-- how many times the same study year was renewed -/
  renewals : Nat
  /-- "uslove za upis u višu godinu studija" are met -/
  meetsNextYear : Bool
  /-- "на захтјев": the person asks to continue -/
  requests : Bool
  deriving DecidableEq, Repr

/-- What happens to the status. -/
structure Conduct where
  /-- the full-time status held so far is ended -/
  ended : Bool
  /-- the person goes on with the same study as a full-time student, paying for it -/
  continuesFullTime : Bool
  deriving DecidableEq, Repr

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- The condition both laws write in the same words. -/
def TwiceRenewed (s : Situation) : Prop :=
  s.fullTime = true ∧ 2 ≤ s.renewals ∧ s.meetsNextYear = false

/-- OZVO čl. 41 st. 2, second sentence, with the content a reading gives it. Condition: as quoted, outside the
theological institutions (čl. 65 st. 1). -/
def statusEnds (content : Conduct → Prop) : Norm Situation Conduct :=
  { source := ozvo "čl. 41 st. 2"
    scope := fun s => s.theological = false ∧ TwiceRenewed s
    deontic := .duty fun _ c => content c }

/-- The status ends and the same study is not continued in it. -/
def Lasting (c : Conduct) : Prop := c.ended = true ∧ c.continuesFullTime = false

/-- The status ends; nothing is said on acquiring it again. -/
def EventOnly (c : Conduct) : Prop := c.ended = true

/-- ZVO čl. 119 st. 3 with st. 2 (quoted above). Conditions: a public institution of the canton, the status lost for the
reason of st. 2, a request. -/
def continueSelfFinanced : Norm Situation Conduct :=
  { source := zvo "čl. 119 st. 3"
    scope := fun s => s.publicInCanton = true ∧ TwiceRenewed s ∧ s.requests = true
    deontic := .permission fun _ c => c.ended = true ∧ c.continuesFullTime = true }

/-- A full-time student at a public university in the canton who renewed the second year twice, has not met the
conditions for the third, and asks to continue. -/
def witness : Situation :=
  { publicInCanton := true, theological := false, fullTime := true, renewals := 2, meetsNextYear := false
    requests := true }

/-- On the lasting reading, the witness may continue full-time under the canton's law and may not under the state's. Two
legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict continueSelfFinanced (statusEnds Lasting) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, by decide, rfl⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
      ⟨true, true⟩, ⟨rfl, rfl⟩, fun h => by cases h.2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the event-only reading the two never collide: what the canton allows starts with the end the state requires. -/
theorem no_collide_event_only (s : Situation) : ¬ Collide continueSelfFinanced (statusEnds EventOnly) s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp.1

end BihLaw.Findings.Bih0740CrossCheck
