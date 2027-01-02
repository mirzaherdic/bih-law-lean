import BihLaw.Findings.Bih4305

/-!
# BIH-4312: who decides the appeal against a municipal decision on a right the municipality created itself, Posavina Canton

* Posavina Zakon o socijalnoj zaštiti (PZ) čl. 7 st. 2: 'Jedinice lokalne samouprave mogu utvrđivati pojedine vrste pomoći iz socijalne zaštite, pod uvjetima i
  na način utvrđen svojim općim aktom.'
* PZ čl. 108 st. 1: 'O pravima iz socijalne zaštite koja se ostvaruju na osnovi članka 7. ovoga Zakona rješava u prvom stupnju upravno tijelo jedinice lokalne
  samouprave.'
* PZ čl. 127 st. 2: 'O žalbi protiv rješenja općinskog upravnog tijela odlučuje ministarstvo nadležno za poslove socijalne zaštite.'
* FBiH Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22) čl. 223 st. 1: 'Ako je u prvostepenom upravnom postupku rješavano na
  osnovu statuta ili propisa općinskog vijeća, u okviru isključivih prava i dužnosti općine, o žalbi protiv tih rješenja u drugom stupnju rješava općinski organ
  određen statutom općine, odnosno organ određen propisom općinskog vijeća.' St. 3 gives the appeal against municipal decisions 'donesena na osnovu kantonalnog
  zakona ili drugog kantonalnog propisa' to the cantonal body.
* ZUP čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije'.

**The reading taken.** A power the municipality may use or leave, on its own terms and with its own money, is within its 'isključiva prava i dužnosti'. ZUP does
not define the words. Grounds: the law on the principles of local self-government (49/06, 51/09) čl. 8 st. 4 and the canton's own law on local self-government
(15/19) čl. 13 st. 2 count a power 'ustanovljena ili predviđena zakonom' as the municipality's own unless a law says it is entrusted, and PZ čl. 7 does not say so;
čl. 47 st. 6 and čl. 54 st. 6 of these laws leave the annulment or change of acts in own matters to the court; and the decision rests on the council's
act, which alone lays down the help and its conditions.

Against it: 'isključiva' may be narrower than 'vlastita' and leave out a matter that cantonal law also regulates; PZ čl. 7 then makes these rights of the
cantonal law, and ZUP čl. 223 st. 3 gives the appeal to the ministry as well (`no_collision_if_cantonal_matter`). No words decide.

**Priority.** Two legal orders. PZ has no clause by which čl. 127 gives way, and ZUP čl. 2 leaves departures to federal laws only, so the ZUP does not give way to
a canton's law.
-/

namespace BihLaw.Findings.Bih4312

open BihLaw
open BihLaw.Findings.Bih4305 (cantonal)

/-- The federal law on administrative procedure. -/
def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := article }

/-- Who can decide the appeal. -/
inductive Body where
  /-- The cantonal ministry competent for social protection. -/
  | ministry
  /-- A body of the municipality. -/
  | municipal
  deriving DecidableEq, Repr

/-- An admissible appeal against a first-instance decision of the administrative body of a municipality in the canton on a kind of help from social protection. -/
structure Appeal where
  /-- The help is one the municipality laid down in its own general act (PZ čl. 7 st. 2), on which the decision rests. -/
  onCouncilAct : Bool
  /-- The help is one of the rights the cantonal law itself gives, for which the municipality only added money (PZ čl. 7 st. 1). -/
  cantonalRight : Bool
  /-- Some law says that this power is entrusted to the municipality ('povjerena'). -/
  entrusted : Bool
  /-- The body the municipality's statute or the council's regulation names for such appeals. -/
  named : Body

/-- PZ čl. 127 st. 2 with čl. 108 st. 1 (quoted above). Conditions encoded: a decision of the municipal administrative body on a right under čl. 7, by either
paragraph. Compliant: the ministry decides. One appeal is decided by one body. -/
def ministryDecides : Norm Appeal Body :=
  { source := cantonal "čl. 127 st. 2"
    scope := fun a => a.onCouncilAct = true ∨ a.cantonalRight = true
    deontic := .duty fun _ b => b = .ministry }

/-- ZUP čl. 223 st. 1 (quoted above), with the meaning of 'u okviru isključivih prava i dužnosti općine' left as a parameter. Compliant: the named body decides. -/
def namedBodyDecides (exclusive : Appeal → Prop) : Norm Appeal Body :=
  { source := zup "čl. 223 st. 1"
    scope := fun a => a.onCouncilAct = true ∧ exclusive a
    deontic := .duty fun a b => b = a.named }

/-- The reading taken: a power no law calls entrusted, used for help that is no right of the cantonal law. -/
def ownMatter (a : Appeal) : Prop := a.entrusted = false ∧ a.cantonalRight = false

/-- Witness: the council of a municipality in the canton introduced a payment for school meals by its own decision; the municipal service refused it to a resident, who
appeals. The statute names a municipal appeals commission. -/
def witness : Appeal :=
  { onCouncilAct := true, cantonalRight := false, entrusted := false, named := .municipal }

/-- The ministry must decide the appeal under the cantonal law, the municipal commission under the ZUP. -/
theorem conflict : GenuineConflict ministryDecides (namedBodyDecides ownMatter) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The other reading: a matter cantonal law regulates, as PZ čl. 7 does all such help, is never 'isključivo' the municipality's. Nothing collides, and ZUP čl. 223
st. 3 gives the appeal to the cantonal body too. -/
theorem no_collision_if_cantonal_matter (a : Appeal) : ¬ Collide ministryDecides (namedBodyDecides fun _ => False) a :=
  fun ⟨_, h, _⟩ => h.1.2

/-- PZ čl. 127 st. 2 read, in keeping with ZUP čl. 223 st. 3, as speaking only of decisions on rights the cantonal law itself gives. -/
def ministryForCantonalRights : Norm Appeal Body :=
  { ministryDecides with scope := fun a => a.cantonalRight = true }

/-- So read, it never meets the ZUP's rule on own matters. -/
theorem no_collision_if_cantonal_rights_only (a : Appeal) : ¬ Collide ministryForCantonalRights (namedBodyDecides ownMatter) a :=
  fun ⟨h1, h2, _⟩ => Bool.noConfusion (h1.1.symm.trans h2.1.2.2)

/-- If the council's regulation itself named the ministry ('organ određen propisom općinskog vijeća' does not say that it must be a municipal one), one decision
would keep both laws. -/
theorem no_collision_if_ministry_named (exclusive : Appeal → Prop) (a : Appeal) (h : a.named = .ministry) :
    ¬ Collide ministryDecides (namedBodyDecides exclusive) a :=
  fun ⟨_, _, hc⟩ => hc .ministry ⟨rfl, h.symm⟩

end BihLaw.Findings.Bih4312
