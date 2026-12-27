import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3539: an insolvent sole trader moves property away by a false contract and harms a creditor: one to five years (RS čl. 254 st. 2) vs a fine or up to one year (čl. 242 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2468.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Mitigation (čl. 53, 54) lowers floors only. One act is no continued offence (čl. 57).
* Is a sole trader's business a 'subjekt privrednog poslovanja'? The code does not define the term. Čl. 251 st. 1 and 252 st. 1 add 'koji ima svojstvo pravnog lica' and čl. 254 does not, so there
  are such entities that are no legal persons, and čl. 254 covers them. That is an inference: čl. 250 and 265 name the 'preduzetnik' on their own. If čl. 254 left traders out, the two would never meet, since
  čl. 242 speaks of the debtor's own property: `no_collision_if_traders_outside`.
* Is čl. 254 st. 2 the special offence for insolvent businesses? Read: no. It also covers persons in a company, whose property is not theirs, and deceit that harms a creditor without making the debtor
  poorer (a creditor tricked into giving up a security). Čl. 242 st. 2 asks that the debtor worsen their own position. Only if čl. 254 st. 2 were compared for traders alone, and every
  harm came from a worsened position, would it be narrower and prevail: `settled_if_only_traders_who_worsen`.
* 'Znatna šteta' (čl. 254 st. 3: two to ten years) is an open term without an amount. The result does not depend on it: three years lie in both ranges. Restructuring or bankruptcy, the other ground
  of st. 3, cannot be opened over a sole trader as such (Zakon o stečaju, Službeni glasnik Republike Srpske 16/16, čl. 3 st. 2); if it could, the range would be the same as for considerable damage.
* Čl. 242 st. 3 (prosecution on a proposal) names only st. 1.
* Priority: one act; no clause; the conditions cross.
* One offence described twice, or two? Čl. 56 st. 1 has a sentence fixed for each of 'više krivičnih djela' and does not say when one act is several. By the test of
  `docs/method/conflicts.md` ("Two penalty bands for one act") there is one: the same person by the same contract takes the same property from the same creditor. Čl. 254 adds the knowledge and the aim, no other harm. Were they two, nothing would collide: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3539

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- Conduct: the punishment fixed for the act: prison in months (0: none), and whether a fine is imposed. -/
structure Punishment where
  prison : Nat
  fine : Bool

/-- A debtor's creditor is cheated. -/
structure Case where
  /-- The offender acts in a business entity (čl. 254 st. 1, 2). -/
  inBusinessEntity : Bool
  /-- That entity is the offender's own business as a sole trader. -/
  soleTrader : Bool
  /-- The debtor's property is the offender's own ('svoju', 'svoje', čl. 242 st. 2). -/
  ownProperty : Bool
  /-- In a business entity the property is the offender's own only where they are a sole trader. -/
  consistent : inBusinessEntity = true → ownProperty = soleTrader
  /-- The offender knows that the entity has become unable to pay (čl. 254 st. 2). -/
  knowsInsolvency : Bool
  /-- The aim is to cheat or harm a creditor (čl. 254 st. 2). -/
  aimsToCheat : Bool
  /-- A false claim acknowledged, a false contract drawn up, or another deceit (both paragraphs). -/
  deceit : Bool
  /-- A creditor is harmed by it (čl. 254 st. 2). -/
  creditorHarmed : Bool
  /-- By it the offender worsens their own property position, in appearance or in fact, and so lessens or prevents the payment of a creditor (čl. 242 st. 2). -/
  positionWorsened : Bool

/-- 'Znatna šteta' (čl. 254 st. 3). -/
def considerableDamage : OpenTerm Case :=
  { term := "znatna šteta", source := kzSource "čl. 254 st. 3", decidedBy := "the criminal court"
    why := "the code gives no amount" }

/-- Čl. 254 st. 2: 'Lice iz stava 1. ovog člana koje, znajući da je taj subjekt postao nesposoban za plaćanje, a u namjeri da izigra ili ošteti povjerioca, prizna neistinito potraživanje, sastavi lažni
ugovor ili nekom drugom prevarnom radnjom ošteti povjerioca, kazniće se kaznom zatvora od jedne do pet godina.' St. 1: 'Ko u subjektu privrednog poslovanja'. St. 3, for 'znatna šteta': 'od dvije do
deset godina'. -/
def insolventBusiness : Norm Case Punishment :=
  { source := kzSource "čl. 254 st. 2, 3"
    scope := fun s => s.inBusinessEntity = true ∧ s.knowsInsolvency = true ∧ s.aimsToCheat = true ∧ s.deceit = true ∧ s.creditorHarmed = true
    deontic := .permission fun s p => p.fine = false ∧
      (¬ considerableDamage.Holds s → 12 ≤ p.prison ∧ p.prison ≤ 60) ∧ (considerableDamage.Holds s → 24 ≤ p.prison ∧ p.prison ≤ 120) }

/-- Čl. 242 st. 2: 'Kaznom iz stava 1. ovog člana kazniće se i ko uništi, ošteti, prikrije, prividno proda ili učini neupotrebljivom svoju cjelokupnu imovinu ili neki njezin sastavni dio, ili prizna
neistinito potraživanje, sastavi lažan ugovor ili nekom drugom radnjom koja za cilj ima prevaru, prividno ili stvarno pogorša svoje imovinsko stanje i time umanji mogućnost ili spriječi namirenje
najmanje jednog od svojih povjerilaca.' St. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def debtorFraud : Norm Case Punishment :=
  { source := kzSource "čl. 242 st. 1, 2"
    scope := fun s => s.ownProperty = true ∧ s.deceit = true ∧ s.positionWorsened = true
    deontic := .duty fun _ p => (p.prison = 0 ∧ p.fine = true) ∨ (3 ≤ p.prison ∧ p.prison ≤ 12) }

/-- Witness: a sole trader who cannot pay signs a false contract that gives the van of the business to a relative; a supplier stays unpaid. -/
def witness : Case :=
  { inBusinessEntity := true, soleTrader := true, ownProperty := true, consistent := fun _ => rfl, knowsInsolvency := true, aimsToCheat := true,
    deceit := true, creditorHarmed := true, positionWorsened := true }

/-- A company's director does the same with the company's van: čl. 254 only. -/
def director : Case := { witness with soleTrader := false, ownProperty := false, consistent := fun _ => rfl, positionWorsened := false }

/-- The trader tricks the creditor into giving up a security and is no poorer: čl. 254 only. -/
def trickedCreditor : Case := { witness with positionWorsened := false }

/-- A private debtor who could still pay hides property by a false contract: čl. 242 only. -/
def privateDebtor : Case :=
  { witness with inBusinessEntity := false, soleTrader := false, consistent := fun h => Bool.noConfusion h, knowsInsolvency := false }

/-- The witness in words: a sole trader who knows that they cannot pay signs a false contract that gives the van of the business to a relative, so that a supplier is left unpaid. They act in a
business unable to pay and by a false contract harm a creditor with that aim (čl. 254 st. 2), and worsen their own position by a false contract so that a creditor cannot be paid (čl. 242 st. 2). Three
years are allowed by the first, whether or not the court holds the damage considerable, and above the one year of the second. One act, no clause on priority, and each paragraph has cases the other
lacks. -/
theorem conflict : GenuineConflict insolventBusiness debtorFraud :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨36, false⟩, ⟨rfl, fun _ => by decide, fun _ => by decide⟩,
      fun h => h.elim (fun h => absurd h.1 (by decide)) (fun h => absurd h.2 (by decide))⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := director) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privateDebtor) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 254 st. 2 for sole traders alone. -/
def onlyTraders : Norm Case Punishment :=
  { insolventBusiness with scope := fun s => insolventBusiness.scope s ∧ s.soleTrader = true }

/-- Also for traders alone čl. 254 st. 2 is not narrower: the tricked creditor stays outside čl. 242. -/
theorem traders_alone_not_narrower : ¬ MoreSpecific onlyTraders debtorFraud :=
  not_moreSpecific_of (t := trickedCreditor) ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.2.2)

/-- For traders alone, and only where the harm comes from a worsened position, čl. 254 st. 2 is special and prevails. -/
theorem settled_if_only_traders_who_worsen :
    Settled { onlyTraders with scope := fun s => onlyTraders.scope s ∧ s.positionWorsened = true } debtorFraud :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨(s.consistent h.1.1.1).trans h.1.2, h.1.1.2.2.2.1, h.2⟩, privateDebtor, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If čl. 254 left sole traders out, nothing would collide. -/
theorem no_collision_if_traders_outside (s : Case) :
    ¬ Collide { insolventBusiness with scope := fun s => insolventBusiness.scope s ∧ s.soleTrader = false } debtorFraud s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans ((s.consistent h.1.1.1.1).symm.trans h.2.1.1.1))

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true insolventBusiness) (ifTwo false debtorFraud) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3539
