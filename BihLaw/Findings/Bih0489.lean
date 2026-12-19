import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0489: a relative who knew that a gift was made to avoid tax is held liable for the donor's tax debt of 100.000 KM, the property being worth 20.000 KM: liable for the transferor's tax obligations (Zakon o Poreznoj upravi FBiH čl. 31 st. 1) vs liability capped at the market value of the property (Pravilnik o procedurama prinudne naplate poreznih obaveza čl. 33 st. 5)

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; consolidation in `corpus/`) and the Federal Minister of Finance's Pravilnik o
procedurama prinudne naplate poreznih obaveza (Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21,
30/24, 27/25; the Tax Administration's consolidation, corrected in MH-298), adopted under čl. 95 of the law (and the
articles the enacting sentence of 50/02 names). Formalized in MH-610.

Dates. Rulebook čl. 33 is the text of 50/02: the amending rulebooks wrote čl. 17, 18, 38, 47–53, 64, 65 and 69
(`meta.json`, MH-298), 31/11 inserted čl. 53a and 27/25 wrote čl. 76–78 and 83–86b (both read again in their Tax
Administration copies in MH-610); none wrote čl. 33. In force since the eighth day after its publication in 2002 (čl. 93). Law čl. 30 and 31
are read in the consolidation; the 44/22 amendment only inserted words into čl. 2 st. 1 (MH-599). The witness is in 2025.

The texts, read whole.
* Law čl. 31 st. 1: 'Lice koje kupi ili primi na poklon imovinu (primalac) drugog lica (prenositelja) odgovorno je za
  porezne obaveze prenositelja, ako je znalo ili imalo razlog da zna da je prenositelj ovu imovinu prenio na primaoca u
  cilju izbjegavanja plaćanja porezne obaveze.' St. 2: 'Postupak dokazivanja da je odgovornost na primaocu iz stava 1.
  ovog člana propisuje se podzakonskim aktima.' The delegation is the procedure of proof, not the extent of the liability.
* Law čl. 30 st. 2, where the law limits a secondary liability itself: 'Porezna obaveza fizičkog lica, prema ovom stavu
  neće prelaziti iznos sredstava koje je, nakon prijema naloga, to fizičko lice potrošilo u druge svrhe …'. Čl. 29 and
  čl. 31 have no such limit.
* Law čl. 95 st. 1 and 3: the Ministry issues bylaws 'u okvirima svojih ovlaštenja i u skladu sa zakonima Federacije';
  'Podzakonski akti Ministarstva ne mogu biti u suprotnosti sa poreznim zakonima'.
* Rulebook čl. 33 st. 1: 'Fizičko ili pravno lice koje kupuje ili prima imovinu (primalac) drugog fizičkog ili pravnog
  lica (davalac) odgovorno je, prema članu 31. Zakona, za obaveze davaoca, ako je primalac znao ili je imao razlog da
  zna da je imovina prenesena u svrhu utaje poreznih obaveza.' St. 2–4: the collection service gathers the facts, hears
  the transferee (five working days) and 'donosi rješenje o odgovornosti primaoca, za neizmirene obaveze davaoca'. St. 5:
  'Odgovornost primaoca je ograničena na tržišnu vrijednost prenesene imovine.' Čl. 7: the liability of čl. 31 is
  subsidiary; it is established only after the Tax Administration tried to collect from the taxpayer.
* Zakon o Poreznoj upravi FBiH čl. 2 st. 1 gives that law's provisions on collection and the other listed matters
  priority over other laws; it orders the law against other laws, not against its own bylaw, and decides nothing here.

Readings the proof rests on.
* **The extent of law čl. 31 st. 1 (`Reading`).** Read as written (`Reading.literal`), the transferee 'odgovorno je za
  porezne obaveze prenositelja': for those obligations, all of them, as čl. 29 st. 2 makes the director liable for the
  company's tax in full; the law caps a secondary liability only where it says so (čl. 30 st. 2) and delegates only the
  procedure of proof (čl. 31 st. 2). Read as liability to the extent of the value received (`Reading.receivedValue`),
  the usual measure of a transferee's liability, the cap of čl. 33 st. 5 only states the law and nothing collides
  (`no_collision_on_receivedValue`). The module proves the conflict on `Reading.literal`.
* Rulebook čl. 33 st. 1's 'u svrhu utaje poreznih obaveza' restates the law's 'u cilju izbjegavanja plaćanja porezne
  obaveze': the paragraph says it applies 'prema članu 31. Zakona'. Both are read as one condition, `toAvoidTax`.
* Rulebook čl. 7 (subsidiarity) decides when the liability is established, not its extent. The situation is the
  decision under čl. 33 st. 4, taken after collection from the taxpayer failed, where both norms govern.
* Both norms fix the amount the decision holds the transferee liable for (a duty each): the law the transferor's unpaid
  obligations, the rulebook at most the market value ('ograničena na'). So the formal shape is two duties no amount meets
  together where the debt exceeds the value: the finding's `kind` is corrected from `permission_conflict` to
  `duty_conflict`. (Read from the transferee's side, the rulebook allows him to refuse payment above the value, which
  the law forbids: the same collision.)

Modelling choices.
* Amounts in fening. Situation: whether the property was bought or received as a gift; whether the transferee knew or
  had reason to know the purpose; whether the transfer was made to avoid tax; whether collection from the transferor was
  tried and failed and the service decides on the transferee's liability (čl. 7, čl. 33 st. 4); the transferor's unpaid
  tax obligations; the property's market value. Conduct: the amount the decision holds the transferee liable for.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0489

/-- How the extent of law čl. 31 st. 1 is read. -/
inductive Reading where
  /-- As written: liable for the transferor's tax obligations. -/
  | literal
  /-- Liable to the extent of the value received. -/
  | receivedValue
  deriving Repr, DecidableEq

/-- A transfer, at the time the collection service decides on the transferee's liability. -/
structure Transfer where
  /-- The transferee bought the property or received it as a gift. -/
  boughtOrGift : Bool
  /-- The transferee knew or had reason to know the purpose of the transfer. -/
  knew : Bool
  /-- The transfer was made to avoid paying tax (law 'u cilju izbjegavanja plaćanja porezne obaveze'; rulebook 'u svrhu utaje poreznih obaveza'). -/
  toAvoidTax : Bool
  /-- Collection from the transferor was tried and failed, and the service decides on the transferee's liability (rulebook čl. 7, čl. 33 st. 4). -/
  deciding : Bool
  /-- The transferor's unpaid tax obligations, in fening. -/
  debt : Nat
  /-- The market value of the transferred property, in fening. -/
  marketValue : Nat
  deriving Repr

/-- The decision on the transferee's liability. -/
structure Decision where
  /-- The amount the transferee is held liable for, in fening. -/
  liableFor : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25", article }

/-- The amount law čl. 31 st. 1 makes the transferee liable for, on each reading. -/
def lawAmount : Reading → Transfer → Nat
  | .literal, s => s.debt
  | .receivedValue, s => min s.debt s.marketValue

/-- Law čl. 31 st. 1: "Lice koje kupi ili primi na poklon imovinu (primalac) drugog lica (prenositelja) odgovorno je
za porezne obaveze prenositelja, ako je znalo ili imalo razlog da zna da je prenositelj ovu imovinu prenio na primaoca
u cilju izbjegavanja plaćanja porezne obaveze."

Conditions encoded: bought or received as a gift, the transferee knew or had reason to know, the transfer was made to
avoid tax, and the liability is being decided. Compliant: the decision holds the transferee liable for the amount the
reading gives (on `Reading.literal`, the transferor's unpaid obligations). -/
def liableForObligations (r : Reading) : Norm Transfer Decision :=
  { source := lawSrc "čl. 31 st. 1"
    scope := fun s => s.boughtOrGift = true ∧ s.knew = true ∧ s.toAvoidTax = true ∧ s.deciding = true
    deontic := .duty fun s d => d.liableFor = lawAmount r s }

/-- Rulebook čl. 33 st. 5, with st. 1 and 4: "Fizičko ili pravno lice koje kupuje ili prima imovinu (primalac) drugog
fizičkog ili pravnog lica (davalac) odgovorno je, prema članu 31. Zakona, za obaveze davaoca, ako je primalac znao ili
je imao razlog da zna da je imovina prenesena u svrhu utaje poreznih obaveza." … "Kada utvrđeni vremenski rok istekne,
Služba donosi rješenje o odgovornosti primaoca, za neizmirene obaveze davaoca." "Odgovornost primaoca je ograničena na
tržišnu vrijednost prenesene imovine."

Conditions encoded: the same as the law's (st. 1), and the service decides (st. 4). Compliant: the amount does not
exceed the market value. -/
def cappedAtValue : Norm Transfer Decision :=
  { source := rulebookSrc "čl. 33 st. 5"
    scope := fun s => s.boughtOrGift = true ∧ s.knew = true ∧ s.toAvoidTax = true ∧ s.deciding = true
    deontic := .duty fun s d => d.liableFor ≤ s.marketValue }

/-- Witness: a tax debt of 100.000 KM, a gift of property worth 20.000 KM to a relative who knew its purpose. -/
def witness : Transfer :=
  { boughtOrGift := true, knew := true, toAvoidTax := true, deciding := true,
    debt := 10000000, marketValue := 2000000 }

/-- Exactly where the debt exceeds the value, the two collide (on the literal reading). -/
theorem collide_iff (s : Transfer) (h : s.boughtOrGift = true ∧ s.knew = true ∧ s.toAvoidTax = true ∧ s.deciding = true) :
    Collide (liableForObligations .literal) cappedAtValue s ↔ s.marketValue < s.debt := by
  constructor
  · intro ⟨_, _, hc⟩
    have hd : ¬ ((⟨s.debt⟩ : Decision).liableFor = s.debt ∧ (⟨s.debt⟩ : Decision).liableFor ≤ s.marketValue) := hc ⟨s.debt⟩
    exact Nat.lt_of_not_le fun hle => hd ⟨rfl, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro d ⟨h1, h2⟩
    simp only [lawAmount] at h1 h2
    omega

theorem collide : Collide (liableForObligations .literal) cappedAtValue witness :=
  (collide_iff witness ⟨rfl, rfl, rfl, rfl⟩).mpr (by decide)

/-- The witness in words: a trader in Zenica owes 100.000 KM of assessed income tax. After the assessment he gives his
brother a flat worth 20.000 KM on the market; the brother knows the gift is made so that the Tax Administration cannot
seize it. Collection from the trader fails, and the collection service decides on the brother's liability (rulebook
čl. 7, čl. 33 st. 2–4). Law čl. 31 st. 1: the brother is liable for the trader's tax obligations, 100.000 KM. Rulebook
čl. 33 st. 5: his liability is limited to 20.000 KM. No amount meets both. The rulebook is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict (liableForObligations .literal) cappedAtValue :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.receivedValue` nothing collides: the law's amount never exceeds the value. -/
theorem no_collision_on_receivedValue (s : Transfer) :
    ¬ Collide (liableForObligations .receivedValue) cappedAtValue s := by
  intro ⟨_, _, hc⟩
  have hd : ¬ ((⟨min s.debt s.marketValue⟩ : Decision).liableFor = min s.debt s.marketValue ∧
      (⟨min s.debt s.marketValue⟩ : Decision).liableFor ≤ s.marketValue) := hc ⟨min s.debt s.marketValue⟩
  exact hd ⟨rfl, Nat.min_le_right _ _⟩

/-- Control: where the property is worth at least the debt, both are met by holding the transferee liable for the debt. -/
theorem no_collision_if_value_covers (r : Reading) (s : Transfer) (hv : s.debt ≤ s.marketValue) :
    ¬ Collide (liableForObligations r) cappedAtValue s := by
  intro ⟨_, _, hc⟩
  cases r with
  | literal =>
    have hd : ¬ ((⟨s.debt⟩ : Decision).liableFor = s.debt ∧ (⟨s.debt⟩ : Decision).liableFor ≤ s.marketValue) :=
      hc ⟨s.debt⟩
    exact hd ⟨rfl, hv⟩
  | receivedValue =>
    have hd : ¬ ((⟨min s.debt s.marketValue⟩ : Decision).liableFor = min s.debt s.marketValue ∧
        (⟨min s.debt s.marketValue⟩ : Decision).liableFor ≤ s.marketValue) := hc ⟨min s.debt s.marketValue⟩
    exact hd ⟨rfl, Nat.min_le_right _ _⟩

/-- Control: a transferee who neither knew nor had reason to know is liable under neither. -/
theorem no_collision_if_not_knowing (r : Reading) (s : Transfer) (h : s.knew = false) :
    ¬ Collide (liableForObligations r) cappedAtValue s := by
  intro ⟨⟨⟨_, hk, _⟩, _⟩, _⟩
  rw [h] at hk
  exact Bool.noConfusion hk

end BihLaw.Findings.Bih0489
