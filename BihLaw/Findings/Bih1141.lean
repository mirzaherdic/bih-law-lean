import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1141: private kindergarten founded by a foreign person in Hercegovačko-neretvanski kanton: domestic legal and natural persons only (Zakon o predškolskom odgoju čl. 7 st. 4, čl. 8 st. 4) vs domestic and foreign persons (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 18 st. 3)

Formalized in MH-929.

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00):
* čl. 7 st. 1–3 name the municipality, two or more municipalities and the canton's Government as founders; st. 4: 'Dječji
  vrtić mogu osnovati i druge domaće pravne i fizičke osobe (u daljnjem tekstu: dječji vrtić u privatnom vlasništvu) uz
  prethodno pribavljenu suglasnost općinskog tijela uprave …'
* čl. 8 st. 4: 'Akt o osnivanju dječjeg vrtića u privatnom vlasništvu donosi domaća pravna, odnosno fizička osoba koja ga
  osniva.'

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 18 st. 3:
'Privatnu predškolsku ustanovu mogu osnovati domaća i strana fizička i pravna lica, u skladu s principima utvrđenim ovim
zakonom i ostalim uvjetima i kriterijima utvrđenim u propisima u oblasti odgoja i obrazovanja.' čl. 3 binds the cantons'
education authorities to the law's norms; čl. 51: the cantons had six months to align their laws.

Modelling choices.
* Situation: a person who wants to found a private kindergarten in the canton. Conduct: whether that person founds it.
* **Reading of čl. 7 st. 4.** The law says who may found a kindergarten and never says 'foreign persons may not'. Its list
  is read as closed, for these reasons. (1) 'domaće' has no other effect. (2) čl. 8 st. 4 is not worded as a permission: the
  founding act of every private kindergarten 'donosi domaća … osoba', and without a founding act there is no kindergarten
  (čl. 10, 11, 13). (3) The canton's primary school law, čl. 19 st. 1 and 3, writes 'domaće i inozemne' where it lets both in.
  (4) Uredba sa zakonskom snagom o ustanovama (corpus/fbih) čl. 2 st. 1 lets a domestic or a foreign person found an
  institution and st. 2 has a law exclude the foreign one for a given activity: 'Zakonom se može utvrditi da strano i pravno
  i fizičko lice ne može osnovati ustanovu za obavljanje određene djelatnosti'. A law that names only domestic persons is
  such a law. If čl. 7 is read as silent on foreign persons nothing collides (`silent_no_collision`).
* 'ostalim uvjetima i kriterijima' of the framework is a condition of its permission (`otherConditions`): programme, staff,
  premises, funds, number of children (canton čl. 12). Being a domestic person cannot be one of them: the framework itself
  answers that question, and such a condition would leave 'strana' without any case.
* The municipal body's consent (čl. 7 st. 4) is among the other conditions; the witness lacks only the domestic status.
* Not a way out: a foreign person may set up a domestic company that founds the kindergarten. Then the founder is another
  person; the framework gives the right to the foreign person itself.
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1141

/-- A person who wants to found a private kindergarten in the canton. -/
structure Founder where
  /-- 'domaća' person; otherwise foreign ('strana'). -/
  domestic : Bool
  /-- A legal person; otherwise a natural one. Both articles treat them alike. -/
  legalPerson : Bool
  /-- The framework's principles and the other conditions of the education regulations are met. -/
  otherConditions : Bool
  deriving Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

/-- čl. 7 st. 4 with čl. 8 st. 4, read as closed: a private kindergarten is founded by a domestic person.
Conditions encoded: any would-be founder of a private kindergarten. Compliant: only a domestic one founds it. -/
def cantonFounder : Norm Founder Bool :=
  { source := cantonSource "čl. 7 st. 4, čl. 8 st. 4"
    scope := fun _ => True
    deontic := .duty fun f c => c = true → f.domestic = true }

/-- Framework čl. 18 st. 3: 'Privatnu predškolsku ustanovu mogu osnovati domaća i strana fizička i pravna lica, u skladu s
principima utvrđenim ovim zakonom i ostalim uvjetima i kriterijima …'
Conditions encoded: the principles and other conditions are met. Allowed: founding, whoever the person is. -/
def frameworkFounder : Norm Founder Bool :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07", article := "čl. 18 st. 3" }
    scope := fun f => f.otherConditions = true
    deontic := .permission fun _ c => c = true }

/-- Witness: in 2026 an Austrian association, with an approved programme, staff, premises and funds, asks to found a
kindergarten in Čapljina. -/
def witness : Founder := { domestic := false, legalPerson := true, otherConditions := true }

/-- The framework law lets the association found the kindergarten; the canton's law keeps founding for domestic
persons. -/
theorem conflict : GenuineConflict cantonFounder frameworkFounder :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a domestic founder collides with nothing. -/
theorem no_collision_domestic (f : Founder) (h : f.domestic = true) : ¬ Collide cantonFounder frameworkFounder f :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The other reading, not taken: čl. 7 st. 4 only permits domestic persons and says nothing of foreign ones. -/
def cantonSilent : Norm Founder Bool :=
  { cantonFounder with scope := fun f => f.domestic = true, deontic := .permission fun _ c => c = true }

/-- On that reading nothing collides: two permissions never do. -/
theorem silent_no_collision (f : Founder) : ¬ Collide cantonSilent frameworkFounder f :=
  fun h => h.2.2

end BihLaw.Findings.Bih1141
