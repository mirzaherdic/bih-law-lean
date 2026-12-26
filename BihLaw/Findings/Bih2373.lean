import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2373: criminal investigation of a judge of the Supreme Court of the Federation for an act in office: not prevented by immunity (Zakon o VSTV čl. 87 st. 2) vs no prosecution for any act in office (Ustav Federacije BiH čl. IV.C.5 st. 2)

Formalized in MH-1784.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 87 (the Council's courts include the Supreme Court of the Federation, čl. 18 tač. d):
* st. 1: 'Sudija ili tužilac ne može biti krivično gonjen, uhapšen ili zadržan u pritvoru niti može odgovarati u građanskom postupku za mišljenja koja daje
  ili za odluke koje donese u okviru svojih službenih dužnosti.'
* st. 2: 'Posjedovanje imuniteta neće spriječiti ili odgoditi istragu u krivičnom ili građanskom postupku koja se o nekoj stvari u skladu sa zakonom vodi
  protiv sudije ili tužioca.'

Ustav Federacije Bosne i Hercegovine:
* čl. IV.C.5 st. 2: 'Sudije sudova Federacije neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju svoje
  funkcije.' The courts of the Federation are the Constitutional and the Supreme Court (čl. IV.C.1 st. 2).
* čl. IV.C.7 tač. 2: 'Plaća i drugi uvjeti obavljanja funkcije, uključujući i imunitet, za sve sudije sudova Federacije utvrđuju se zakonom.'

Zakon o krivičnom postupku Federacije BiH (ZKP):
* čl. 223: where an approval is needed 'za krivično gonjenje', 'tužitelj ne može pokrenuti, odnosno nastaviti istragu niti podići optužnicu' without it.
* čl. 231 st. 1: 'Tužitelj naređuje provođenje istrage ako postoji osnovana sumnja da je izvršeno krivično djelo.' St. 3: no investigation 'ako postoje druge
  okolnosti koje isključuju krivično gonjenje'.

**The reading that decides.** Is an investigation already 'krivično gonjenje'?
* Yes (`conflict`): this is how the procedure law of the Federation uses the word. Čl. 223 treats opening an investigation as a step of the prosecution, and
  čl. 231 st. 3 rules an investigation out where prosecution is excluded.
* No, prosecution begins with the indictment: then an investigation that ends without charges honours both (`no_collision_if_from_indictment`). For this
  speaks čl. 87 itself: st. 1 forbids to prosecute ('krivično gonjen'), and st. 2 lets the investigation of the same judge go on.

Modelling choices.
* Situation: a judge suspected of an offence. Conduct: how far the prosecutor goes: nothing, an investigation, charges.
* **'Imunitet'** in st. 2 is any immunity the judge has. Read as the narrow one of st. 1 only, the case of a decision in office is still
  covered by both texts (`conflict_decision`).
* **'U skladu sa zakonom'** is written as the ground of ZKP čl. 231 st. 1, an `OpenTerm`. If the words also took in čl. 231 st. 3, so that the wider immunity makes
  the investigation unlawful, the state law would not allow it and nothing would collide (`no_collision_if_immunity_makes_unlawful`); but st. 2 would then
  give way to the very immunity it says is no obstacle.
* **An act in office** can be an offence: falsifying the record of a case assigned to the judge.
* **Čl. 93** of the state law ends contrary provisions of laws, not of constitutions, so it is no exception here.
* **Čl. IV.C.7 tač. 2** leaves the immunity to 'zakon'. It does not say that the law may take away what čl. IV.C.5 grants, so it is no clause by which čl. IV.C.5 gives
  way. Two legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2373

/-- What the judge is suspected of. -/
inductive Act where
  /-- 'mišljenja koja daje ili … odluke koje donese u okviru svojih službenih dužnosti' (state law čl. 87 st. 1). -/
  | opinionOrDecision
  /-- Another act in the performance of the office. -/
  | otherActInOffice
  | outsideOffice
  deriving Repr, DecidableEq

/-- A judge suspected of an offence. -/
structure Case where
  /-- The judge sits in the Constitutional or the Supreme Court of the Federation (Ustav FBiH čl. IV.C.1 st. 2). -/
  courtNamed : Bool
  /-- The Council appoints the judge, so the state law covers the judge (čl. 17 tač. 1, 18). -/
  underStateLaw : Bool
  act : Act
  deriving Repr, DecidableEq

/-- How far the prosecutor goes. -/
inductive Conduct where
  | nothing
  | investigate
  | charge
  deriving Repr, DecidableEq

/-- What 'krivično gonjen' in the Constitution begins with. -/
inductive Prosecution where
  | fromInvestigation
  | fromIndictment
  deriving Repr, DecidableEq

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

def constitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

def procedureLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- Whether there is well-founded suspicion is for the prosecutor to judge. -/
def suspicion : OpenTerm Case :=
  { term := "osnovana sumnja da je izvršeno krivično djelo", source := procedureLaw "čl. 231 st. 1",
    decidedBy := "the prosecutor who orders the investigation",
    why := "whether the evidence gathered points to an offence is weighed in each case" }

/-- State law čl. 87 st. 2 (quoted above). Conditions encoded: a judge the state law covers; an investigation 'u skladu sa zakonom', that is on
well-founded suspicion. Permitted: the investigation is run whatever immunity the judge has. -/
def mayInvestigate : Norm Case Conduct :=
  { source := stateLaw "čl. 87 st. 2"
    scope := fun s => s.underStateLaw = true ∧ suspicion.Holds s
    deontic := .permission fun _ c => c = .investigate }

/-- čl. IV.C.5 st. 2 (quoted above). Conditions encoded: a judge of the courts it names; any act in the performance of the office. Compliant: no
step that is prosecution on the reading `r`. -/
def noProsecution (r : Prosecution) : Norm Case Conduct :=
  { source := constitution "čl. IV.C.5 st. 2"
    scope := fun s => s.courtNamed = true ∧ s.act ≠ .outsideOffice
    deontic := .duty fun _ c => c ≠ .charge ∧ (r = .fromInvestigation → c ≠ .investigate) }

/-- A judge of the Supreme Court of the Federation suspected of an offence by the given act. -/
def suspected (act : Act) : Case := { courtNamed := true, underStateLaw := true, act }

theorem collides (act : Act) (hact : act ≠ .outsideOffice) (h : Determined [suspicion] (suspected act)) :
    GenuineConflictAt mayInvestigate (noProsecution .fromInvestigation) (suspected act) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, hact⟩,
    ⟨.investigate, rfl, fun hc => hc.2 rfl rfl⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The judge is suspected of having falsified the record of a case assigned to them, an act in office that is neither an opinion nor a decision. On
well-founded suspicion the state law lets the investigation run; the Constitution excludes prosecution, of which the investigation is a part. -/
theorem conflict (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h⟩

/-- The same for a decision in office, where the judge has the immunity of čl. 87 st. 1 too. -/
theorem conflict_decision (h : Determined [suspicion] (suspected .opinionOrDecision)) :
    GenuineConflict mayInvestigate (noProsecution .fromInvestigation) :=
  ⟨_, collides _ (by decide) h⟩

/-- Control: if prosecution begins with the indictment, the investigation honours both. -/
theorem no_collision_if_from_indictment (s : Case) : ¬ Collide mayInvestigate (noProsecution .fromIndictment) s := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c = .investigate := hc
  subst hc'
  exact hn ⟨by decide, fun h => Prosecution.noConfusion h⟩

/-- 'U skladu sa zakonom' read with ZKP čl. 231 st. 3, the immunity of the Constitution counted among the circumstances that exclude prosecution. -/
def mayInvestigateUnlessImmune : Norm Case Conduct :=
  { mayInvestigate with
    exceptions := [{ source := procedureLaw "čl. 231 st. 3", holds := (noProsecution .fromInvestigation).scope }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_immunity_makes_unlawful (s : Case) :
    ¬ Collide mayInvestigateUnlessImmune (noProsecution .fromInvestigation) s :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.Mem.head _) hb.1

end BihLaw.Findings.Bih2373
