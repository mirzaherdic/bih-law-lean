import BihLaw.Defeasible

/-!
# BIH-3155: guarantee of citizenship issued by the RS ministry: the state form tells the foreigner to sue within two months (state guarantee rulebook 7/14 čl. 6 st. 1 with its annex) vs within 30 days (form of the RS evidence rulebook 86/14 čl. 12 st. 1 with Prilog 1; RS procedure law čl. 198 st. 3 with the RS law on administrative disputes čl. 15 st. 2)

Formalized in MH-2175. Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine (Službeni glasnik BiH 7/14, in force
29. 1. 2014); Правилник о начину прибављања доказа … (Službeni glasnik Republike Srpske 86/14, published 29. 9. 2014, in force on the eighth day after).

* State rulebook čl. 2 st. 1: 'Garanciju izdaje nadležni organ entiteta (Federalno ministarstvo unutrašnjih poslova i Ministarstvo uprave i lokalne
  samouprave Republike Srpske)'. Čl. 6 st. 1: 'Obrazac garancije se nalazi u prilogu ovog pravilnika i čini njegov sastavni dio'. Annex: 'Protiv ove
  odluke nije dozvoljena žalba, ali se ista može osporavati u upravnom sporu podnošenjem tužbe kod suda ___ (naziv suda) u roku od dva mjeseca od dana
  uručenja.'
* RS rulebook čl. 12 st. 1: 'Гаранција се издаје на обрасцу …, који се налази у Прилогу 1. овог правилника, који чини његов саставни дио'. Prilog 1: 'Против
  ове гаранције није дозвољена жалба, али се може тужбом покренути управни спор пред надлежним окружним судом ___ (назив суда) у року од 30 дана од дана
  уручења.'
* RS Закон о општем управном поступку (ZUP) čl. 198 st. 3: 'Кад се против решења може покренути управни спор, у упутству се наводи ком се суду тужба
  подноси, у ком року …'. RS Zakon o upravnim sporovima (ZUS) čl. 15 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta'.

**They collide.** The document the RS ministry issues is one, with one instruction on the remedy. The state form has it say two months, the RS form 30 days.

**The difference first claimed is none.** The candidate rested on the number and date of the Ministry of Civil Affairs' consent, which the state rulebook
lists (čl. 6 st. 1 tač. c) and the RS list leaves out. The state form itself has no line for them: the Ministry writes its consent, with number and date, on
the finished guarantee (čl. 6 st. 2), and the RS form does not stand in the way (`consent_compatible`).

**Priority.** Two legal orders, and neither rulebook gives way to the other: nothing settles the pair. Against the RS laws the same holds
(`conflict_with_law`).

**The reading not taken.** The period printed in the state form is a pattern, to be replaced by the period of the law that governs the action. Then
nothing collides (`no_collision_if_period_is_to_be_adapted`). But the form leaves blank what is to be filled in (the court, for one), and prints the period.

**What it leads to.** ZUP čl. 198 st. 4: a party who follows a wrong instruction suffers no harm from it. The pair is a defect of the forms, not a lost right.
-/

namespace BihLaw.Findings.Bih3155

open BihLaw

/-- A time limit as an instruction words it. -/
inductive Limit where
  | days (n : Nat)
  | months (n : Nat)
  deriving DecidableEq, Repr

inductive Issuer where
  /-- Federalno ministarstvo unutrašnjih poslova -/
  | federalMinistry
  /-- Ministarstvo uprave i lokalne samouprave Republike Srpske -/
  | rsMinistry
  deriving DecidableEq, Repr

/-- A guarantee that is being issued to a foreigner. -/
structure Guarantee where
  issuer : Issuer
  deriving DecidableEq, Repr

/-- The finished document. -/
structure Document where
  /-- the time limit for the action, in the instruction on the remedy -/
  courtAction : Limit
  /-- the consent of the Ministry of Civil Affairs is written on it, with its number and date -/
  consentOnIt : Bool
  deriving DecidableEq, Repr

def stateRulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article }

def rsRulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- State rulebook čl. 6 st. 1 and annex with čl. 2 st. 1 (quoted above). Condition encoded: a guarantee issued by the competent body of an entity (every
situation). Compliant: the instruction gives two months. -/
def stateForm : Norm Guarantee Document :=
  { source := stateRulebook "čl. 6 st. 1; Prilog"
    enacted := 20140129
    scope := fun _ => True
    deontic := .duty fun _ d => d.courtAction = .months 2 }

/-- RS rulebook čl. 12 st. 1 and Prilog 1 with čl. 9 st. 1 (quoted above). Condition encoded: the guarantee is issued by the RS ministry. Compliant: the
instruction gives 30 days. -/
def rsForm : Norm Guarantee Document :=
  { source := rsRulebook "čl. 12 st. 1; Prilog 1"
    enacted := 20141007
    scope := fun g => g.issuer = .rsMinistry
    deontic := .duty fun _ d => d.courtAction = .days 30 }

/-- RS ZUP čl. 198 st. 3 with RS ZUS čl. 15 st. 2 (quoted above). Condition encoded: the act of an RS body against which an action may be brought.
Compliant: the instruction gives the time limit of the law, 30 days. -/
def rsLaw : Norm Guarantee Document :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Закон о општем управном поступку",
        gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article := "čl. 198 st. 3" }
    scope := fun g => g.issuer = .rsMinistry
    deontic := .duty fun _ d => d.courtAction = .days 30 }

/-- The RS ministry issues a guarantee to a foreigner who lives in Banja Luka. -/
def witness : Guarantee := ⟨.rsMinistry⟩

theorem two_limits (d : Document) : ¬ (d.courtAction = .months 2 ∧ d.courtAction = .days 30) :=
  fun ⟨h, h'⟩ => Limit.noConfusion (h.symm.trans h')

/-- `witness`: the ministry must use the state form, which says two months, and its own form, which says 30 days. One document cannot say both. -/
theorem conflict : GenuineConflict stateForm rsForm :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, two_limits⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the laws that govern the instruction and the action in Republika Srpska. -/
theorem conflict_with_law : GenuineConflict stateForm rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, two_limits⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- State rulebook čl. 6 st. 1 tač. c with st. 2: the guarantee bears the number and date of the consent. -/
def stateConsent : Norm Guarantee Document :=
  { source := stateRulebook "čl. 6 st. 1 tač. c"
    enacted := 20140129
    scope := fun _ => True
    deontic := .duty fun _ d => d.consentOnIt = true }

/-- Control: the element first claimed collides with nothing. A document on the RS form can bear the consent. -/
theorem consent_compatible (g : Guarantee) : ¬ Collide stateConsent rsForm g :=
  fun ⟨_, _, h⟩ => h ⟨.days 30, true⟩ ⟨rfl, rfl⟩

/-- The state form under the reading not taken: the printed period stands for `lawful`, the one of the law that governs the action. -/
def stateFormAdapted (lawful : Guarantee → Limit) : Norm Guarantee Document :=
  { stateForm with deontic := .duty fun g d => d.courtAction = lawful g }

theorem no_collision_if_period_is_to_be_adapted (lawful : Guarantee → Limit) (h : ∀ g, g.issuer = .rsMinistry → lawful g = .days 30)
    (g : Guarantee) : ¬ Collide (stateFormAdapted lawful) rsForm g :=
  fun ⟨_, hr, hn⟩ => hn ⟨.days 30, true⟩ ⟨(h g hr.1).symm, rfl⟩

/-- Control: the RS form does not reach a guarantee of the Federal ministry. -/
theorem apart_in_federation (g : Guarantee) (h : g.issuer = .federalMinistry) : ¬ Collide stateForm rsForm g :=
  fun ⟨_, hr, _⟩ => Issuer.noConfusion (h.symm.trans hr.1)

end BihLaw.Findings.Bih3155
