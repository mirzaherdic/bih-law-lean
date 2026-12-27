import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3233, cross-check (MH-2410)

Second formalization, written without reading `BihLaw.Findings.Bih3233` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2410 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` ("the law") and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/` ("the rulebook").

**The texts.**

* Law čl. 15 st. 2 tač. 2: the place of supply is in BiH where "se obavlja prijevoz, a ako se prijevoz obavlja i u Bosni i Hercegovini i u inozemstvu (u
  daljem tekstu: međunarodni transport), odredbe ovog zakona primjenjuju se samo na onaj dio prijevoza izvršen u Bosni i Hercegovini".
* Law čl. 1 st. 2: the territory of BiH includes "i zračni prostor i morsko područje". Čl. 3 tač. 1: VAT is paid on supplies for
  consideration by a taxable person on that territory.
* Law čl. 16: the Authority may set the place of supply only for the services of čl. 15 st. 2 tač. 4 and the hire of means of transport.
* Rulebook čl. 21 st. 4: "Kod usluga prevoza, BiH je mjesto obavljanja usluge,ako je čitava dionica puta na kojoj se prevoz obavlja u BiH"; a) passenger transport
  partly abroad is divided by kilometres and the BiH part taxed; "d) kod prekograničnog pomorskog, riječnog i vazdušnog prevoza
  putnika i robe ne utvrđuje se dionica puta u BiH."

**Reading.** Without a BiH section (tač. d) nothing of the route is taxed in BiH, since a) taxes only that section and the opening words need the whole route in
BiH. `clash_if_whole_taxed` covers the other conceivable reading, that the whole journey is taxed: it clashes with the law too.
No exemption of the law reaches passenger flights: čl. 28 frees supplies to aircraft and ships, not the carriage of passengers. The
carriage of exported and imported goods is exempt (čl. 27 st. 1 tač. 2, čl. 26 st. 1 tač. 7), so for them the two rules lead to the same tax; those cases are exceptions.
Small firms (čl. 44) and the travel agents' scheme (čl. 46) are set aside likewise.
-/

namespace BihLaw.Findings.Bih3233CrossCheck

open BihLaw

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article }

/-- One transport service, measured in kilometres of its route. -/
structure Situation where
  /-- for consideration, by a taxable person registered for VAT (law čl. 3 tač. 1, 57) -/
  taxableSupply : Bool
  /-- by air, river or sea -/
  airRiverOrSea : Bool
  /-- kilometres over the territory of BiH, its air space included (law čl. 1 st. 2) -/
  kmInBih : Nat
  kmAbroad : Nat
  /-- carriage of exported or imported goods (law čl. 27 st. 1 tač. 2; čl. 26 st. 1 tač. 7) -/
  exportedOrImportedGoods : Bool
  /-- a scheme with its own base: small firms (law čl. 44), travel agents (čl. 46) -/
  specialScheme : Bool
  deriving DecidableEq, Repr

/-- The kilometres whose share of the fare is taxed in BiH. -/
abbrev Conduct := Nat

/-- Law čl. 15 st. 2 tač. 2 with čl. 1 st. 2 and čl. 3 tač. 1: of international transport, exactly the part performed in BiH is taxed. -/
def lawTaxesBihPart : Norm Situation Conduct :=
  { source := zpdv "čl. 15 st. 2 tač. 2"
    scope := fun s => s.taxableSupply = true ∧ 0 < s.kmInBih ∧ 0 < s.kmAbroad
    exceptions :=
      [ { source := zpdv "čl. 27 st. 1 tač. 2; čl. 26 st. 1 tač. 7", holds := fun s => s.exportedOrImportedGoods = true },
        { source := zpdv "čl. 44; čl. 46", holds := fun s => s.specialScheme = true } ]
    deontic := .duty fun s c => c = s.kmInBih }

/-- Rulebook čl. 21 st. 4 tač. d: for cross-border sea, river and air transport no section in BiH is determined, so none is taxed. -/
def rulebookNoBihPart : Norm Situation Conduct :=
  { source := pravilnik "čl. 21 st. 4 tač. d"
    scope := fun s => s.airRiverOrSea = true ∧ 0 < s.kmInBih ∧ 0 < s.kmAbroad
    deontic := .duty fun _ c => c = 0 }

theorem collide_for_air_river_sea (s : Situation) (h : lawTaxesBihPart.applies s) (ha : s.airRiverOrSea = true) :
    Collide lawTaxesBihPart rulebookNoBihPart s := by
  refine ⟨h, Norm.applies_of_no_exceptions rfl ⟨ha, h.1.2.1, h.1.2.2⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h0 : s.kmInBih = 0 := h1.symm.trans h2
  have hk := h.1.2.1
  omega

/-- A carrier registered for VAT flies a passenger for a fare from Sarajevo to Vienna: 120 km over BiH, 400 km abroad. -/
def witness : Situation :=
  { taxableSupply := true, airRiverOrSea := true, kmInBih := 120, kmAbroad := 400, exportedOrImportedGoods := false
    specialScheme := false }

theorem witness_law : lawTaxesBihPart.applies witness := by
  refine ⟨⟨rfl, by decide, by decide⟩, ?_⟩
  intro e he
  simp only [lawTaxesBihPart, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- Were tač. d read as leaving the whole route taxed, it would still clash: the law taxes only the part in BiH. -/
theorem clash_if_whole_taxed (s : Situation) (h : lawTaxesBihPart.applies s) (c : Nat) :
    ¬ (c = s.kmInBih ∧ c = s.kmInBih + s.kmAbroad) := by
  have hk := h.1.2.2
  omega

theorem unsettled : ¬ Settled lawTaxesBihPart rulebookNoBihPart ∧ ¬ Settled rulebookNoBihPart lawTaxesBihPart :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3233.** The witness flight is performed partly in BiH air space, so the law taxes that part of the fare; it is
cross-border air transport, so the rulebook determines no such part. A bylaw does not displace its law. -/
theorem conflict : GenuineConflict lawTaxesBihPart rulebookNoBihPart :=
  ⟨witness, collide_for_air_river_sea witness witness_law rfl, unsettled⟩

/-- Control: a clause letting the Authority set the place of supply of transport. Čl. 16 is such a clause for other services only. -/
def ifLawYields : Norm Situation Conduct :=
  { lawTaxesBihPart with yields := fun src => src.rank = .bylaw }

theorem settled_if_law_yields : Settled rulebookNoBihPart ifLawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3233CrossCheck
