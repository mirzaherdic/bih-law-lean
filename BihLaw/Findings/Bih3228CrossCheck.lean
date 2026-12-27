import BihLaw.Defeasible

/-!
# BIH-3228, second formalization (MH-2405)

Written from the claim and the articles alone. The law makes an exchange of goods for other goods a supply and taxes the value of what is
exchanged; the rulebook says the mutual delivery of electricity with a household producing its own is no exchange and taxes
only the positive difference.
-/

namespace BihLaw.Findings.Bih3228CrossCheck

/-- The VAT law, consolidated text of April 2025. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- The rulebook the Upravni odbor UIO issued under čl. 70 of the law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article := article }

/-- A period of deliveries of electricity between two persons in Bosnia and Herzegovina. Values in KM without VAT. -/
structure Situation where
  /-- One side is a taxpayer. -/
  supplierTaxable : Bool
  /-- The other side is a taxpayer, or becomes one by these deliveries. -/
  otherTaxable : Bool
  /-- Inside the distribution system. -/
  distribution : Bool
  /-- The other side produces for its own needs from renewable sources, and stores electricity in the system for later use. -/
  ownNeedsRenewable : Bool
  /-- Each side's electricity is the counterpart of the other's. -/
  reciprocal : Bool
  /-- Value of the electricity the taxpayer delivers. -/
  delivered : Nat
  /-- Value of the electricity the other side delivers to it. -/
  received : Nat
  deriving Repr, DecidableEq

/-- The part of the taxpayer's delivery that is paid for in electricity, not in money. -/
def Situation.exchanged (s : Situation) : Nat := min s.delivered s.received

/-- The part paid for in money. -/
def Situation.paid (s : Situation) : Nat := s.delivered - s.received

/-- Čl. 4 st. 2: "Dobrima se smatraju i … električna energija"; st. 3 tač. 7: "Prometom dobara … smatra se i: … razmjena
dobara za druga dobra ili usluge." Čl. 20 st. 4: "Pri razmjeni dobara i usluga, osnovicom se smatra vrijednost dobara ili
usluga koje supredmet razmjene" (so printed); the part paid in money is taxed on the money (st. 1). -/
def exchange : Norm Situation Nat :=
  { source := law "čl. 4 st. 3 tač. 7; čl. 20 st. 4"
    scope := fun s => s.supplierTaxable = true ∧ s.reciprocal = true ∧ 0 < s.delivered ∧ 0 < s.received
    deontic := .duty fun s base => base = s.exchanged + s.paid }

/-- Rulebook čl. 10 st. 2: "Razmjenom se, u smislu člana 4. stav (3) tačka 7) Zakona o PDV-u, ne smatra međusobna isporuka
električne energije unutar distributivnog sistema, kada se ona vrši između poreznog obveznika i lica koje nije porezni
obveznik koje proizvodi električnu energiju za vlastite potrebe iz obnovljivih izvora i takvom međusobnom isporukom ne
postaje porezni obveznik, pri čemu lice koje nije porezni obveznik tom aktivnošću skladišti električnu energiju unutar
distributivnog sistema u cilju naknadnog korištenja za vlastite potrebe." Čl. 22 st. 9: the base "čini pozitivna razlika
između vrijednosti električne energije isporučene od strane poreznog obveznika … i vrijednosti električne energije koju je
isporučilo lice koje nije porezni obveznik". Subtraction of naturals gives 0 where there is no positive difference. -/
def netDifference : Norm Situation Nat :=
  { source := rulebook "čl. 10 st. 2; čl. 22 st. 9"
    scope := fun s => s.supplierTaxable = true ∧ s.otherTaxable = false ∧ s.distribution = true ∧
      s.ownNeedsRenewable = true ∧ s.reciprocal = true ∧ 0 < s.delivered ∧ 0 < s.received
    deontic := .duty fun s base => base = s.delivered - s.received }

/-- The supplier delivers electricity worth 100 KM to a household and takes 40 KM worth from its solar panels. -/
def household : Situation :=
  { supplierTaxable := true, otherTaxable := false, distribution := true, ownNeedsRenewable := true, reciprocal := true
    delivered := 100, received := 40 }

/-- The law's base is the value of all the electricity delivered. -/
theorem law_base (s : Situation) : s.exchanged + s.paid = s.delivered := by
  unfold Situation.exchanged Situation.paid
  omega

/-- **BIH-3228.** The base is 100 KM by the law and 60 KM by the rulebook. The rulebook cannot take a case out of the law's
notion of exchange; the ranks differ, so nothing settles it. -/
theorem conflict : GenuineConflict exchange netDifference := by
  refine ⟨household, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c = 100 := h.1
  have h2 : c = 60 := h.2
  omega

/-- They collide in every case the rulebook covers, not only in the witness. -/
theorem collide_everywhere (s : Situation) (h : netDifference.scope s) : Collide exchange netDifference s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.2.2.2.1, h.2.2.2.2.2.1, h.2.2.2.2.2.2⟩,
    Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c hc
  have h1 : c = s.exchanged + s.paid := hc.1
  have h2 : c = s.delivered - s.received := hc.2
  have hd := h.2.2.2.2.2.1
  have hr := h.2.2.2.2.2.2
  rw [law_base] at h1
  omega

/-! ## If electricity for electricity is no exchange 'za druga dobra'

The delivery is then still a supply of goods (čl. 4 st. 1 and 2) for a consideration partly in things. -/

/-- Čl. 20 st. 1: the base is "oporezivi iznos naknade (u novcu, stvarima ili uslugama)"; st. 3: "Ako naknada ili dio naknade
nije plaćen u novcu, već u obliku prometa dobara i usluga, osnovicom se smatra tržišna vrijednost tih dobara i usluga". -/
def inKind : Norm Situation Nat :=
  { source := law "čl. 4 st. 1 i 2; čl. 20 st. 1 i 3"
    scope := exchange.scope
    deontic := .duty fun s base => base = s.paid + s.received }

/-- The net base collides with these provisions too: what the household delivers is part of the consideration. -/
theorem conflict_in_kind : GenuineConflict inKind netDifference := by
  refine ⟨household, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c = 100 := h.1
  have h2 : c = 60 := h.2
  omega

end BihLaw.Findings.Bih3228CrossCheck
