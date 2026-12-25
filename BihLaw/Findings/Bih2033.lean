import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2033 (rejected): pending proceedings for an income tax misdemeanour: ended under 'this law' (Brčko Zakon o porezu na dohodak čl. 47 st. 3) vs judged by the law in force when the act was committed (Statute čl. 39 st. 1)

Formalized in MH-1467.

Zakon o porezu na dohodak (Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25):
* čl. 47 st. 3: 'Prekršajni postupci koji su započeti prije stupanja na snagu ovog zakona, a za koje nije izrečena prekršajna sankcija, završit će se
  po odredbama ovog zakona.';
* čl. 33 st. 9: 'Izuzetno od stava 1 ovog člana, ukoliko je predmet zakupa poljoprivredno zemljište, porezni obveznik nije obavezan podnositi poreznu
  prijavu i izuzet je od odredbi člana 38 ovog zakona, pod uslovom da ne ostvaruje dohodak i iz drugih izvora.'
Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26), čl. 39 st. 1: 'krivična i druga kažnjiva djela
biti utvrđena i presude donijete u skladu sa zakonom ili propisom koji je na snazi u vrijeme kada je djelo počinjeno. U izuzetnim slučajevima,
krivičnim zakonima se može propisati da imaju retroaktivno dejstvo, ali samo ukoliko je novi zakon ili propis povoljniji za počinioca.'

**Where st. 3 comes from.** The act of 2010 had no such paragraph. The Zakon o dopunama Zakona o porezu na dohodak (5/25) has three articles: čl. 1 adds st. 9
to čl. 33, čl. 2, headed 'Prelazna odredba', adds st. 3 to čl. 47, čl. 3 is the entry into force. St. 3 is thus the transitional rule of that amendment.

**Why nothing collides.** All that differs between the law before and after the amendment is čl. 33 st. 9, which frees the lessor of farmland without
other income from filing a return, and so from the misdemeanour of not filing one (Zakon o Poreznoj upravi čl. 76 st. 1 tač. a, st. 4). For that lessor the new
law is the more favourable one, and the Statute's own exception lets it apply. For everybody else the earlier and the new rules are the same, and a judgment
under either honours both provisions (`not_genuine`).

**The other reading.** If 'stupanje na snagu ovog zakona' were 28 December 2010, the entry into force of the act itself (čl. 50), the clause, written in
2025, would have no case left: proceedings cannot be conducted after three years from the act (Zakon o Poreznoj upravi čl. 81; `none_left_if_2010`).
-/

namespace BihLaw.Findings.Bih2033

structure Case where
  /-- The offender leases out farmland, has no other income, and is charged with not filing the return (čl. 33 st. 9). -/
  farmlandReturn : Bool
  /-- The act was committed before the amendment entered into force. -/
  committedBefore : Bool
  /-- The misdemeanour proceedings were started before the amendment entered into force. -/
  startedBefore : Bool
  /-- A sanction had been imposed by then. -/
  sanctioned : Bool
  deriving Repr

/-- The version of the law under which the misdemeanour is established and punished. -/
inductive Applied where
  | earlier
  | amended
  deriving Repr, DecidableEq

/-- What a version of the law says of the charge: whether it is a misdemeanour at all. Only čl. 33 st. 9 makes a difference. -/
def punishable (k : Case) : Applied → Bool
  | .earlier => true
  | .amended => !k.farmlandReturn

def incomeTax (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25", article := article }

def statut (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article := article }

/-- Čl. 47 st. 3. Conditions encoded: proceedings started before the amendment, no sanction imposed yet. Compliant: a result under the amended law. -/
def endUnderAmended : Norm Case Applied :=
  { source := incomeTax "čl. 47 st. 3, čl. 33 st. 9"
    scope := fun k => k.startedBefore = true ∧ k.sanctioned = false
    deontic := .duty fun k a => punishable k a = punishable k .amended }

/-- Čl. 39 st. 1, third sentence: the retroactive law is more favourable, here because the act is no longer a misdemeanour. -/
def moreFavourable : Exception Case :=
  { source := statut "čl. 39 st. 1", holds := fun k => punishable k .earlier = true ∧ punishable k .amended = false }

/-- Čl. 39 st. 1, second sentence. Conditions encoded: a punishable act committed under the earlier law, not judged yet. Compliant: a result under the
earlier law. -/
def lawWhenCommitted : Norm Case Applied :=
  { source := statut "čl. 39 st. 1"
    scope := fun k => k.committedBefore = true ∧ k.sanctioned = false
    exceptions := [moreFavourable]
    deontic := .duty fun k a => punishable k a = punishable k .earlier }

/-- Farmland: the Statute's exception applies. Any other charge: both versions of the law give the same result. -/
theorem not_genuine : ¬ GenuineConflict endUnderAmended lawWhenCommitted := by
  intro ⟨k, hg⟩
  cases hk : k.farmlandReturn with
  | true =>
    have hd : lawWhenCommitted.Defeated k :=
      ⟨moreFavourable, List.mem_singleton.2 rfl, rfl, show (!k.farmlandReturn) = false by rw [hk]; rfl⟩
    exact not_genuine_of_defeated (Or.inr hd) hg
  | false =>
    exact hg.1.2.2 .amended ⟨rfl, show (!k.farmlandReturn) = true by rw [hk]; rfl⟩

/-- Control: without the Statute's exception the lessor of farmland would be a collision, so the exception is what decides it. -/
theorem clash_without_exception : GenuineConflict endUnderAmended { lawWhenCommitted with exceptions := [] } :=
  ⟨⟨true, true, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun a ⟨h1, h2⟩ => by
      have h : false = true := (show punishable _ a = false from h1).symm.trans h2
      exact Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on the other reading (committed by 2010, judged in 2025 or later) the three years of čl. 81 leave no proceedings. -/
theorem none_left_if_2010 (committed judged : Nat) (h1 : committed ≤ 2010) (h2 : 2025 ≤ judged) : ¬ judged ≤ committed + 3 := by
  omega

end BihLaw.Findings.Bih2033
