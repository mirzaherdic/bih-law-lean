import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3233: International passenger flight from a BiH airport: the part flown over BiH is taxed (Zakon o PDV čl. 15 st. 2 tač. 2) vs no BiH part is determined (Pravilnik o primjeni Zakona o PDV čl. 21 st. 4 tač. d)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05 to 20/25; the Parliamentary Assembly's unofficial
consolidated text) and the Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (93/05 to 45/26; 93/05 with the thirteen amending rulebooks applied in `corpus/`). Formalized in MH-2214.

Modelling choices.
* Situation: one transport service for consideration by a taxable person, with its kilometres in BiH and abroad. Conduct:
  the kilometres whose price is put into the taxable base.
* Law čl. 15 st. 2 tač. 2 places transport where it is carried out and, for international transport, applies the law 'samo
  na onaj dio prijevoza izvršen u Bosni i Hercegovini': the base takes exactly the BiH part. The law's exemptions that
  reach a transport service are those linked to the export or import of goods (čl. 27 st. 1 tač. 2, čl. 26 tač. 7),
  written as an `Exception`. Čl. 28 frees supplies to ships and airlines, not the tickets they sell.
* Rulebook čl. 21 st. 4 tač. d does not say what follows when no BiH part is determined: that nothing is taxed (the likelier
  reading, since the lead-in makes BiH the place only of transport wholly in BiH) or that the whole is. The norm is written
  so that it covers both: the base takes none of the route or all of it, never a BiH part. The clash holds on either.
* Law čl. 16 lets the UIO fix the place of supply only for the services of čl. 15 st. 2 tač. 4 and the hire of vehicles, so
  not for transport.
-/

namespace BihLaw.Findings.Bih3233

open BihLaw

/-- Means of transport. -/
inductive Mode where
  | air
  | river
  | sea
  | road
  | rail
  deriving DecidableEq, Repr

/-- A transport service. -/
structure Transport where
  /-- A service for consideration by a taxable person in its business (law čl. 3 st. 1 tač. 1). -/
  taxableSupply : Bool
  mode : Mode
  /-- Directly linked to the export or import of goods, and so freed (law čl. 27 st. 1 tač. 2, čl. 26 tač. 7). -/
  linkedToExportOrImport : Bool
  /-- Kilometres carried out in BiH. -/
  kmInBiH : Nat
  /-- Kilometres carried out abroad. -/
  kmAbroad : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The transport is carried out both in BiH and abroad: 'međunarodni transport' (law), 'prekogranični' (rulebook). -/
def crossBorder (t : Transport) : Prop := 0 < t.kmInBiH ∧ 0 < t.kmAbroad

/-- Law čl. 27 st. 1 tač. 2: "pružanje usluga, uključujući i prijevoz i druge pomoćne usluge, koje su direktno povezane sa
izvozom ili uvozom dobara", and čl. 26 tač. 7: "usluge povezane s uvozom dobara". -/
def goodsTrade : Exception Transport :=
  { source := lawSrc "čl. 27 st. 1 tač. 2, čl. 26 tač. 7"
    holds := fun t => t.linkedToExportOrImport = true }

/-- Law čl. 15 st. 2 tač. 2: "se obavlja prijevoz, a ako se prijevoz obavlja i u Bosni i Hercegovini i u inozemstvu (u
daljem tekstu: međunarodni transport), odredbe ovog zakona primjenjuju se samo na onaj dio prijevoza izvršen u Bosni i
Hercegovini;".

Conditions encoded: a taxable person's transport for consideration, partly in BiH and partly abroad; exception: transport
linked to export or import. Compliant: the kilometres taxed are those in BiH. -/
def taxBiHPart : Norm Transport Nat :=
  { source := lawSrc "čl. 15 st. 2 tač. 2"
    scope := fun t => t.taxableSupply = true ∧ crossBorder t
    exceptions := [goodsTrade]
    deontic := .duty fun t taxedKm => taxedKm = t.kmInBiH }

/-- Rulebook čl. 21 st. 4 tač. d: "kod prekograničnog pomorskog, riječnog i vazdušnog prevoza putnika i robe ne utvrđuje se
dionica puta u BiH."

Conditions encoded: a taxable person's cross-border transport by air, river or sea. Compliant: no BiH part is divided off,
so either nothing of the route is taxed or all of it. -/
def noBiHPart : Norm Transport Nat :=
  { source := rulebookSrc "čl. 21 st. 4 tač. d"
    scope := fun t => t.taxableSupply = true ∧ crossBorder t ∧ (t.mode = .air ∨ t.mode = .river ∨ t.mode = .sea)
    deontic := .duty fun t taxedKm => taxedKm = 0 ∨ taxedKm = t.kmInBiH + t.kmAbroad }

/-- Witness: a passenger flight with 150 km over BiH and 400 km abroad (assumed distances). -/
def witness : Transport :=
  { taxableSupply := true, mode := .air, linkedToExportOrImport := false, kmInBiH := 150, kmAbroad := 400 }

/-- Every cross-border transport by air, river or sea not linked to export or import collides. -/
theorem collide_of (t : Transport) (hr : noBiHPart.scope t) (hx : t.linkedToExportOrImport = false) :
    Collide taxBiHPart noBiHPart t := by
  refine ⟨⟨⟨hr.1, hr.2.1⟩, ?_⟩, Norm.applies_of_no_exceptions rfl hr, ?_⟩
  · intro e he hs
    cases he with
    | head =>
      have hs' : t.linkedToExportOrImport = true := hs
      rw [hx] at hs'
      exact Bool.noConfusion hs'
    | tail _ h => cases h
  · obtain ⟨_, ⟨h1, h2⟩, _⟩ := hr
    intro c hc
    obtain ⟨ha, hb⟩ := hc
    have ha' : c = t.kmInBiH := ha
    have hb' : c = 0 ∨ c = t.kmInBiH + t.kmAbroad := hb
    omega

theorem collide : Collide taxBiHPart noBiHPart witness :=
  collide_of witness ⟨rfl, ⟨by decide, by decide⟩, Or.inl rfl⟩ rfl

/-- The witness in words: an airline registered for VAT sells a passenger a ticket from Sarajevo to Vienna; part of the
flight is over BiH, the rest abroad. Under law čl. 15 st. 2 tač. 2 the law applies to the part carried out in BiH, so that
share of the price is taxed, no more and no less. Under rulebook čl. 21 st. 4 tač. d no BiH part is determined, so either
nothing or the whole price is taxed. No base honours both. The rulebook is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict taxBiHPart noBiHPart :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: transport linked to the export or import of goods is freed by the law itself; nothing collides. -/
theorem no_collision_goods_trade (t : Transport) (h : t.linkedToExportOrImport = true) :
    ¬ Collide taxBiHPart noBiHPart t :=
  not_collide_of_defeated_left ⟨goodsTrade, List.mem_singleton.mpr rfl, h⟩

/-- Control: a bus is outside tač. d (the rulebook's tač. a has its BiH part taxed, as the law does). -/
theorem no_collision_road (t : Transport) (h : t.mode = .road) : ¬ Collide taxBiHPart noBiHPart t := by
  intro hc
  have hm : t.mode = .air ∨ t.mode = .river ∨ t.mode = .sea := hc.2.1.1.2.2
  rw [h] at hm
  rcases hm with hm | hm | hm <;> exact Mode.noConfusion hm

end BihLaw.Findings.Bih3233
