import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1184: foreign person as founder of a kindergarten in Zapadnohercegovački kanton: municipalities and domestic persons only (Zakon o predškolskom odgoju i naobrazbi čl. 6) vs domestic and foreign persons (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 18 st. 3)

Formalized in MH-942, in the shape of BIH-0788 (the canton's secondary school law) and BIH-1141.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by position):
* čl. 6 st. 1: 'Dječji vrtić mogu osnovati: 1. općine, 2. domaće pravne i fizičke osobe.' st. 2: 'Dječji vrtić mogu zajednički
  osnovati općine i domaća fizička i pravna osoba.'
* čl. 8 st. 1: 'Općina, vjerska zajednica te pravna i fizička osoba koja osniva dječji vrtić, dužna je akt o osnivanju
  dostaviti Ministarstvu … radi ocjene sukladnosti tog akta sa zakonom.' čl. 9: no entry in the court register without the
  Ministry's decision that the founding act accords with the law.
* čl. 25 st. 8 and čl. 35: the special regime of private kindergartens, for one founded by a 'domaća pravna ili fizička osoba
  iz članka 6. stavka 1. točke 2.'

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 18 st. 3:
'Privatnu predškolsku ustanovu mogu osnovati domaća i strana fizička i pravna lica, u skladu s principima utvrđenim ovim
zakonom i ostalim uvjetima i kriterijima utvrđenim u propisima u oblasti odgoja i obrazovanja.' čl. 3 and čl. 51 bind the
cantons.

Modelling choices.
* Situation: a natural or legal person who alone wants to found a private kindergarten in the canton. Conduct: whether that
  person founds it.
* **Reading of čl. 6.** The law never says 'foreign persons may not'. Its list is read as closed, for these reasons. (1)
  'domaće' has no other effect, and st. 2 repeats it for joint founding. (2) čl. 25 st. 8 and čl. 35 give the private regime
  only to kindergartens of domestic persons under čl. 6; a foreign person's kindergarten would be private and yet under the
  rules for municipal ones. (3) The canton's other laws write 'domaća i strana' where they let both in: Zakon o visokom
  obrazovanju čl. 15 st. 1, Zakon o zdravstvenoj zaštiti čl. 48 st. 1 and 5, Zakon o ljekarničkoj djelatnosti čl. 11. (4)
  Uredba sa zakonskom snagom o ustanovama (Službeni list RBiH 6/92, 8/93, 13/94) čl. 2 lets domestic and foreign persons
  found institutions and has a law exclude the foreign ones for a given activity; a law that names only domestic persons is
  such a law.
* Against it: čl. 8 st. 1 writes 'pravna i fizička osoba' without 'domaća'. It sets the founder's duty to submit the founding
  act, not who may be a founder, and its object is a founder čl. 6 already admits. If čl. 6 is read as silent on foreign
  persons nothing collides (`silent_no_collision`).
* 'ostalim uvjetima i kriterijima' of the framework is a condition of its permission (`otherConditions`): programme, staff,
  premises, funds (canton čl. 11). Being domestic cannot be one of them: the framework itself answers that question, and such
  a condition would leave 'strana' without any case.
* čl. 1 st. 3 ('Dječji vrtići su javne ustanove …') describes the service; čl. 6 and 35 show that a kindergarten may have a
  private founder, and that is the framework's 'privatna predškolska ustanova'.
* Not a way out: a foreign person may set up a domestic company that founds the kindergarten. Then the founder is another
  person; the framework gives the right to the foreign person itself.
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1184

/-- A person who wants to found a private kindergarten in the canton. -/
structure Founder where
  /-- 'domaća' person; otherwise foreign ('strana'). -/
  domestic : Bool
  /-- A legal person; otherwise a natural one. Both articles treat them alike. -/
  legalPerson : Bool
  /-- The framework's principles and the other conditions of the education regulations are met. -/
  otherConditions : Bool
  deriving Repr

/-- čl. 6 st. 1, read as closed: 'Dječji vrtić mogu osnovati: 1. općine, 2. domaće pravne i fizičke osobe.'
Conditions encoded: any natural or legal person who would found a kindergarten (a municipality is outside the situation type).
Compliant: only a domestic one founds it. -/
def cantonFounder : Norm Founder Bool :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o predškolskom odgoju i naobrazbi",
        gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := "čl. 6 st. 1" }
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

/-- Witness: in 2026 an association registered in Croatia, with an approved programme, staff, premises and funds, wants to
found a kindergarten in Široki Brijeg. -/
def witness : Founder := { domestic := false, legalPerson := true, otherConditions := true }

/-- The framework law lets the association found the kindergarten; the canton's law keeps founding for municipalities and
domestic persons. -/
theorem conflict : GenuineConflict cantonFounder frameworkFounder :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a domestic founder collides with nothing. -/
theorem no_collision_domestic (f : Founder) (h : f.domestic = true) : ¬ Collide cantonFounder frameworkFounder f :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The other reading, not taken: čl. 6 only permits the founders it names and says nothing of foreign persons. -/
def cantonSilent : Norm Founder Bool :=
  { cantonFounder with scope := fun f => f.domestic = true, deontic := .permission fun _ c => c = true }

/-- On that reading nothing collides: two permissions never do. -/
theorem silent_no_collision (f : Founder) : ¬ Collide cantonSilent frameworkFounder f :=
  fun h => h.2.2

end BihLaw.Findings.Bih1184
