import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0733: election of academic staff 'u svim slučajevima' by public competition (Okvirni zakon o visokom obrazovanju čl. 34) vs promotion and re-election by an internal competition (Bosansko-podrinjski kanton Goražde, Закон о високом образовању čl. 76 st. 6)

Formalized in MH-761; the shape of BIH-0662 (Tuzlanski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 34: 'Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s kriterijima određenim
  zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci.'
* čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir …' (re-election and promotion are elections).

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26):
* čl. 76 st. 1: 'Избор академског особља које заснива радни однос на високошколској установи врши се јавним конкурсом …';
  st. 2: 'Конкурс из става (1) овог члана обавезно се расписује и објављује у најмање једном дневном листу и на веб
  страници високошколске установе.'
* čl. 76 st. 6: 'Избор у више звање и реизбор академског особља проводи се објављивањем интерног конкурса на начин
  утврђен статутом.'
* čl. 86 st. 1: 'Радни однос у високошколској установи заснива се путем јавног конкурса, односно јавног огласа …, изузев у
  случају напредовања или реизбора.'
* čl. 152 st. 1: a fine for an institution that does not run the election 'у исто или више звање у складу са одредбама
  члана 76. овог Закона'.

Modelling choices.
* Situation: the election of a person to an academic title at an institution in the canton. Conduct: the competition on
  which it is decided, that is whether it is announced and whether persons outside the institution may apply.
* 'javni konkurs' is announced and open to anyone who meets the conditions; 'интерни конкурс' is announced and confined to
  the institution's own staff. The cantonal act uses the two words in one article for two procedures and exempts promotion
  and re-election from the public one (čl. 86 st. 1). The statute fixes how the internal competition is announced, not
  whether it is internal.
* 'проводи се' is a duty (čl. 152 st. 1 fines its breach).
* Cantonal čl. 77 (election and engagement without an employment contract, by the statute) is another procedure; the
  witness is employed.
* Theological institutions are outside the framework law (čl. 65): an `Exception`. The cantonal act has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question not decided here (as
  in BIH-0326, BIH-0328). Cantonal čl. 15 applies the framework law to 'питања која нису уређена овим Законом'; the matter
  is regulated in čl. 76, and a cantonal clause cannot make the framework law yield. Two legal orders, no clause by which
  one norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0733

/-- An election to an academic title at a higher education institution in the canton. -/
structure Election where
  /-- The person is already employed at the institution in an academic title. -/
  onStaff : Bool
  /-- 'избор у више звање' -/
  higherTitle : Bool
  /-- 'реизбор': the same title again. -/
  reelection : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- The competition on which the election is decided. -/
structure Competition where
  announced : Bool
  /-- Persons outside the institution may apply. -/
  openToOutsiders : Bool
  deriving Repr

/-- 'javni konkurs': announced and open to anyone who meets the conditions. -/
def Competition.isPublic (c : Competition) : Prop := c.announced = true ∧ c.openToOutsiders = true

/-- 'интерни конкурс': announced, and confined to the institution's own staff. -/
def Competition.isInternal (c : Competition) : Prop := c.announced = true ∧ c.openToOutsiders = false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- Framework čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Election :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 34. Conditions encoded: every election of academic staff (the situation type; 'u svim slučajevima').
Exception: čl. 65. Compliant: a public competition. -/
def frameworkPublic : Norm Election Competition :=
  { source := frameworkSource "čl. 34"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => c.isPublic }

/-- Cantonal čl. 76 st. 6. Conditions encoded: a person already on the academic staff (one who enters employment is under
st. 1), elected to a higher title or re-elected. Compliant: an internal competition. `enacted`: čl. 161, the eighth day
after publication on 19 February 2026. -/
def cantonInternal : Norm Election Competition :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article := "čl. 76 st. 6" }
    enacted := 20260227
    scope := fun s => s.onStaff = true ∧ (s.higherTitle = true ∨ s.reelection = true)
    deontic := .duty fun _ c => c.isInternal }

/-- Witness: a docent employed at a university in the canton whose five-year period (čl. 75 st. 1) ends and who seeks
re-election as docent. -/
def witness : Election :=
  { onStaff := true, higherTitle := false, reelection := true, theological := false }

theorem framework_applies {s : Election} (h : s.theological = false) : frameworkPublic.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact fun ht => Bool.noConfusion (h.symm.trans ht)

theorem clash (s : Election) : Deontic.Clash frameworkPublic.deontic cantonInternal.deontic s :=
  fun _ ⟨hp, hi⟩ => Bool.noConfusion (hp.2.symm.trans hi.2)

/-- In the witness both norms govern: the re-election of a docent is an election of academic staff, which the framework
law wants decided on a public competition in all cases and the cantonal law on an internal one. A competition is open to
persons outside the institution or it is not. Different legal orders, no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkPublic cantonInternal :=
  ⟨witness,
    ⟨framework_applies rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, .inr rfl⟩, clash _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for a promotion: a docent on the staff elected associate professor. -/
theorem conflict_promotion :
    Collide frameworkPublic cantonInternal { witness with higherTitle := true, reelection := false } :=
  ⟨framework_applies rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩, clash _⟩

/-- Control: a person who enters employment is outside čl. 76 st. 6 (st. 1 asks for a public competition, as the framework
law does). -/
theorem no_collision_new_employment :
    ¬ Collide frameworkPublic cantonInternal { witness with onStaff := false } :=
  fun ⟨_, h, _⟩ => Bool.noConfusion h.1.1

end BihLaw.Findings.Bih0733
