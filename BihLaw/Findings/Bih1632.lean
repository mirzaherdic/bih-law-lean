import BihLaw.Defects

/-!
# BIH-1632: the offence of the ZDK police commissioner who 'ne donese pravilnik o plaćama i naknadama (član 30.)', where čl. 30 asks the Government to adopt the act and the Ministry to propose it, and asks nothing of the commissioner

Formalized in MH-908.

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/17,
4/22, 4/24, 16/25; amendments applied in `corpus/`, no official consolidated text).

* čl. 33: 'Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM bit će kažnjen za prekršaj policijski komesar ako: … e) ako ne
  donese pravilnik o plaćama i naknadama (član 30.).' 4/22 čl. 3 (in force 5. 2. 2022) put 'policijski komesar' for 'ministar'.
* čl. 30: 'Vlada Kantona će na prijedlog Ministarstva donijeti uredbu o uslovima, kriterijima i načinu ostvarivanja naknada i
  drugih materijalnih prava utvrđenih ovim zakonom u roku od 60 dana od dana stupanja na snagu ovog zakona.'
* The Ministry's proposal is the minister's: Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona čl. 20 st. 2 tač. c
  ('predlaže donošenje propisa iz nadležnosti Ministarstva'). The commissioner heads the Uprava policije (its čl. 22 st. 1) and
  adopts regulations only 'za koje je ovlašten zakonom' (tač. d); no provision of the pay law authorises one.

**The reading.** An item that fines an omission is read with the article it cites: the omission fined is a breach of the duty
that article lays on the person fined. The act itself points there. Every item of čl. 33 names the article that holds the duty (čl. 7
st. 1, 10, 12 st. 2, 14 to 29, 30), and the project reads penal items so (BIH-0578, BIH-0625, BIH-0675). The law on
misdemeanours says so of every omission: Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25; it covers offences
set by cantonal laws, čl. 12 st. 1) čl. 2 st. 2: 'Odgovornost za prekršaj pretpostavlja izvršenu ili propuštenu protivpravnu
skrivljenu radnju …'; čl. 13: 'Prekršaj je izvršen u vrijeme kada je počinilac radio ili bio dužan raditi …'. Not taken: that it is
enough that the commissioner did not adopt the act, whether or not he had to. `live_on_words_alone` shows that the item
then has cases: he would be fined for what another body did not do, or even once it did. The finding rests on the first reading.

Modelling choices.
* A situation is an omission: the person, what was omitted (adopting the act or proposing it), and whether the period of čl. 30
  has passed. Conduct: whether the person is fined.
* 'pravilnik' (tač. e) and 'uredba' (čl. 30) are taken for the same act, in favour of the item: read as another act, it would have
  no provision at all behind it.
-/

namespace BihLaw.Findings.Bih1632

/-- The persons and bodies the two articles could concern. -/
inductive Person where
  | government
  /-- heads the Ministry, whose proposal čl. 30 requires -/
  | minister
  | policeCommissioner
  deriving Repr, DecidableEq

/-- A step towards the act of čl. 30. -/
inductive Step where
  /-- 'donijeti' -/
  | adopt
  /-- 'na prijedlog' -/
  | propose
  deriving Repr, DecidableEq

/-- An omission: the person did not take the step. -/
structure Omission where
  person : Person
  step : Step
  /-- the 60 days of čl. 30 have passed -/
  periodPassed : Bool
  deriving Repr

/-- The steps čl. 30 asks for, and of whom: the Government adopts, the Ministry (the minister) proposes. -/
def art30Asks : Person → Step → Prop
  | .government, .adopt => True
  | .minister, .propose => True
  | _, _ => False

/-- The omission is a breach of čl. 30: it asks this person for this step, and the period has passed. -/
def Omission.breachesArt30 (o : Omission) : Prop :=
  art30Asks o.person o.step ∧ o.periodPassed = true

/-- čl. 33 tač. e with the person fined and the step omitted as parameters.

Conditions encoded: the person is the one čl. 33 names; the omission is of the step the item names; the omission breaches the
article the item cites ('(član 30.)'). No exception is written elsewhere. Conduct: whether the person is fined ('bit će
kažnjen za prekršaj'). -/
def offence (person : Person) (step : Step) (date : Nat) : Norm Omission Bool :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
        gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 33 tač. e" }
    enacted := date
    scope := fun o => o.person = person ∧ o.step = step ∧ o.breachesArt30
    deontic := .duty fun _ fined => fined = true }

/-- The item in force: 'policijski komesar ako … ne donese'. -/
def item : Norm Omission Bool := offence .policeCommissioner .adopt 20220205

/-- Čl. 30 asks nothing of the commissioner, so no omission of his to adopt the act breaches it: the item has no case. -/
theorem defect : DeadRule item := by
  intro ⟨p, st, _⟩ ⟨hp, hs, ha, _⟩
  cases hp
  cases hs
  exact ha

/-- The words of 13/17 ('ministar ako … ne donese') had no case either: čl. 30 has the Ministry propose, not adopt. The
amendment of 2022 only moved the item further from čl. 30. -/
theorem dead_since_2017 : DeadRule (offence .minister .adopt 20171208) := by
  intro ⟨p, st, _⟩ ⟨hp, hs, ha, _⟩
  cases hp
  cases hs
  exact ha

/-- Control: an item fining the minister who 'ne predloži' the act is live. -/
theorem repaired_live : ¬ DeadRule (offence .minister .propose 20220205) :=
  not_deadRule_of_scope (s := ⟨.minister, .propose, true⟩) ⟨rfl, rfl, trivial, rfl⟩

/-- The reading not taken: the words alone, without a breach of the cited article. -/
def itemOnWordsAlone : Norm Omission Bool :=
  { item with scope := fun o => o.person = .policeCommissioner ∧ o.step = .adopt }

/-- On that reading the item has cases, so the finding depends on the reading. -/
theorem live_on_words_alone : ¬ DeadRule itemOnWordsAlone :=
  not_deadRule_of_scope (s := ⟨.policeCommissioner, .adopt, true⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1632
