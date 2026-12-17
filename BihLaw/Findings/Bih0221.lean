import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0221 (rejected): estate when no heir answers the court's notice within a year: handed over to the municipal assembly (RS Zakon o nasljeđivanju čl. 151 st. 2) vs inherited by Republika Srpska as part of its property (čl. 20 st. 1 and 3, čl. 7; Zakon o vanparničnom postupku čl. 136)

Zakon o nasljeđivanju (Službeni glasnik Republike Srpske 1/09, 55/09 Ispravka, 91/16, 28/19, 82/19; čl. 7, 20, 151 and 153
as in 1/09) and Zakon o vanparničnom postupku (Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24; čl. 136 and
225 as in 36/09). Formalized in MH-476.

čl. 151 (heading 'Postupak za zaostavštinu kada su nasljednici nepoznati') st. 1: 'Ako nije poznato da li ima
nasljednika, sud će oglasom pozvati lica koja polažu pravo na nasljeđe da se prijave sudu.' St. 2: 'Ako se po isteku
jedne godine od objavljivanja oglasa ne pojavi nijedan nasljednik, zaostavština se predaje nadležnoj skupštini opštine,
ali se s tim nasljednik koji bi se javio najkasnije u roku od deset godina od predaje zaostavštine ne lišava prava da mu
se preda zaostavština ili dio koji mu pripada.'

čl. 20 st. 1: 'Republika Srpska nasljeđuje ako ostavilac nema drugih zakonskih nasljednika.' St. 3: 'Zaostavština koju
Republika Srpska nasljedi postaje dio imovine Republike Srpske.' čl. 7: 'Zaostavština bez nasljednika postaje svojina
Republike Srpske.' čl. 153: 'Zaostavština umrlog lica prelazi po sili zakona na njegove nasljednike u trenutku njegove
smrti.' ZVP čl. 136: '… ne javi se niko ko polaže pravo na nasljeđe, sud će donijeti rješenje u skladu sa članom 20.
Zakona o nasleđivanju …'

The decision. The provisions answer two questions, not one. čl. 20, čl. 7 and ZVP čl. 136 say who inherits and whose
property the estate becomes: Republika Srpska, declared heir by the court's decision. čl. 151 st. 2 says to whom the
estate is handed over ('predaje'): the municipal assembly. Three marks of the text show that 'predaje' hands over
possession, not ownership:
* the same paragraph uses the same verb for the heir who comes forward within ten years ('da mu se preda zaostavština');
  that heir owns the estate since the death by force of law (čl. 153), so handing it to him can only hand him
  possession;
* where the heirs exist but did not come forward, the estate belongs to them (čl. 153) and is still handed to the
  municipal assembly; a handover of ownership would take it from them, which the ten-year clause does not say;
* the ZVP, for a thing that has become 'svojina Republike Srpske', has the court hand it to 'organu jedinice lokalne
  samouprave na čijem se području nalazi sjedište suda' (čl. 225 st. 1): in the same legal order a local unit receives
  what belongs to Republika Srpska.
On that reading the court declares Republika Srpska heir and hands the estate to the municipal assembly, and that one
course of action honours every provision (`compatible`): no collision in any situation (`not_genuine`,
`not_genuine_zvp`).

Read as fixing one conduct (to whom the estate goes), the pair would collide where heirs are unknown and in fact do not
exist, and since neither scope is narrower and both are provisions of one act, the collision would be genuine
(`literal_genuine`); that reading gives 'predaje' two meanings in one paragraph.

Modelling choices.
* Situation: an estate in probate: whether it is known that there are heirs, whether a year has passed since the
  notice, whether an heir came forward, and whether the deceased in fact has other legal heirs.
* Conduct: the court's disposition: whom it declares heir (owner) and to whom it hands the estate.
-/

namespace BihLaw.Findings.Bih0221

/-- An estate in probate. -/
structure Estate where
  /-- It is known whether the deceased has heirs (čl. 151 st. 1: 'Ako nije poznato da li ima nasljednika'). -/
  heirsKnown : Bool
  /-- A year has passed since the court's notice was published (čl. 151 st. 2). -/
  yearSinceNotice : Bool
  /-- An heir came forward ('ne pojavi nijedan nasljednik'). -/
  heirAppeared : Bool
  /-- The deceased in fact has other legal heirs (čl. 20 st. 1: 'nema drugih zakonskih nasljednika'). -/
  otherHeirs : Bool
  deriving Repr

/-- A person who may receive the estate. -/
inductive Person where
  | republikaSrpska
  | municipalAssembly
  | heirs
  deriving Repr, DecidableEq

/-- What the court does with the estate: whom it declares heir (owner), and to whom it hands the estate over. -/
structure Disposition where
  owner : Person
  handedTo : Person
  deriving Repr

def zon : String := "Zakon o nasljeđivanju"

def zonSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := zon
    gazette := "Službeni glasnik Republike Srpske 1/09, 55/09 (Ispravka), 91/16, 28/19 (odluka Ustavnog suda), 82/19"
    article }

def zvpSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o vanparničnom postupku"
    gazette := "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24", article }

/-- The case of čl. 151 st. 2: heirs not known, a year since the notice, nobody came forward. -/
def unknownAndSilent (e : Estate) : Prop :=
  e.heirsKnown = false ∧ e.yearSinceNotice = true ∧ e.heirAppeared = false

/-- čl. 20 st. 1 and 3 with čl. 7: "Republika Srpska nasljeđuje ako ostavilac nema drugih zakonskih nasljednika." /
"Zaostavština koju Republika Srpska nasljedi postaje dio imovine Republike Srpske." / "Zaostavština bez nasljednika
postaje svojina Republike Srpske."

Condition encoded: the deceased has no other legal heirs. Compliant: Republika Srpska is the owner. -/
def art20 : Norm Estate Disposition :=
  { source := zonSrc "čl. 20 st. 1, st. 3; čl. 7"
    scope := fun e => e.otherHeirs = false
    deontic := .duty fun _ d => d.owner = .republikaSrpska }

/-- ZVP čl. 136: "Kad sud utvrdi da nema nasljednika, ili kad se ne zna da li ima nasljednika, a u roku propisanom
ovim zakonom ne javi se niko ko polaže pravo na nasljeđe, sud će donijeti rješenje u skladu sa članom 20. Zakona o
nasleđivanju …"

Conditions encoded: the court found there are no heirs, or heirs are not known and nobody came forward within the
time. Compliant: the decision declares Republika Srpska heir. -/
def zvp136 : Norm Estate Disposition :=
  { source := zvpSrc "čl. 136"
    scope := fun e => (e.heirsKnown = true ∧ e.otherHeirs = false) ∨ unknownAndSilent e
    deontic := .duty fun _ d => d.owner = .republikaSrpska }

/-- čl. 151 st. 2: "Ako se po isteku jedne godine od objavljivanja oglasa ne pojavi nijedan nasljednik, zaostavština se
predaje nadležnoj skupštini opštine …"

Conditions encoded (with st. 1): heirs not known, a year since the notice, no heir came forward. Compliant: the estate
is handed over to the municipal assembly (possession; see the module doc). -/
def art151 : Norm Estate Disposition :=
  { source := zonSrc "čl. 151 st. 2"
    scope := unknownAndSilent
    deontic := .duty fun _ d => d.handedTo = .municipalAssembly }

/-- The course of action that honours all three: Republika Srpska declared heir, the estate handed to the municipal
assembly. -/
def declareAndHand : Disposition := { owner := .republikaSrpska, handedTo := .municipalAssembly }

/-- In every situation one disposition honours both čl. 20 (with čl. 7) and čl. 151 st. 2: their contents never clash. -/
theorem compatible (e : Estate) : ¬ Deontic.Clash art20.deontic art151.deontic e :=
  fun h => h declareAndHand ⟨rfl, rfl⟩

/-- čl. 20 (with čl. 7) and čl. 151 st. 2 never collide: one disposition honours both. The rejection names this
theorem. -/
theorem not_genuine : ∀ e, ¬ GenuineConflictAt art20 art151 e :=
  fun e h => compatible e h.1.2.2

/-- Nor do ZVP čl. 136 and čl. 151 st. 2. -/
theorem not_genuine_zvp : ∀ e, ¬ GenuineConflictAt zvp136 art151 e := by
  intro e ⟨⟨_, _, h⟩, _⟩
  exact h declareAndHand ⟨rfl, rfl⟩

/-! ### The one-conduct reading -/

/-- čl. 20 and čl. 7 read as fixing to whom the estate goes. -/
def art20One : Norm Estate Person :=
  { source := zonSrc "čl. 20 st. 1, st. 3; čl. 7"
    scope := fun e => e.otherHeirs = false
    deontic := .duty fun _ p => p = .republikaSrpska }

/-- čl. 151 st. 2 read as fixing to whom the estate goes. -/
def art151One : Norm Estate Person :=
  { source := zonSrc "čl. 151 st. 2"
    scope := unknownAndSilent
    deontic := .duty fun _ p => p = .municipalAssembly }

/-- Witness: a man dies with no relatives anyone knows of; the notice is published; a year passes and nobody comes
forward; in fact he has no heirs. -/
def witness : Estate := { heirsKnown := false, yearSinceNotice := true, heirAppeared := false, otherHeirs := false }

/-- Heirs exist but did not come forward: čl. 151 only. -/
def silentHeirs : Estate := { witness with otherHeirs := true }

/-- An estate known to have no heirs: čl. 20 only. -/
def knownNoHeirs : Estate := { witness with heirsKnown := true }

theorem literal_collides : Collide art20One art151One witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun p ⟨h1, h2⟩ => by subst h1; exact Person.noConfusion h2⟩

/-- On the one-conduct reading the collision would be genuine: the scopes cross, both provisions are of one act, and
neither has a clause on priority. The rejection rests on reading 'predaje' as the handover of possession it is for the
heir who comes forward later. -/
theorem literal_genuine : GenuineConflict art20One art151One :=
  ⟨witness, literal_collides,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := knownNoHeirs) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := silentHeirs) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0221
