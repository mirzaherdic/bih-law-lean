import BihLaw.Defeasible

/-!
# BIH-2562: pension claimant who is not yet a pensioner: the federal pension institute registers them for health insurance (FBiH rulebook on applications for entry in the unified system of contributions čl. 11 st. 3) vs it files applications for pensioners, and others only when a law authorises it (FBiH law on the unified system čl. 13 st. 5)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Law ("L"): Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09, 109/12, 86/15, 30/16, 96/21).

* R čl. 11 st. 3: 'Zdravstveno osiguranje budućih korisnika prava na penziju, u periodu od podnošenja zahtjeva za penzionisanje do dostavljanja prijave elektronskim putem …, za
  podnosioca zahtjeva koji ispunjava uslove za sticanje prava na penziju, osigurat će se na način što će Federalni zavod za penzijsko i invalidsko osiguranje popuniti obrazac JS3100
  u pojedinačnim slučajevima, na osnovu kojeg će nadležna ispostava Porezne uprave unijeti i obraditi podatke iz prijave'.
* L čl. 13 st. 5: 'Federalni zavod za penzijsko i invalidsko osiguranje podnosi: 1) prijavu na osiguranje, odjavu sa osiguranja i prijavu promjena u osiguranju za penzionere na
  zdravstveno osiguranje; 2) mjesečnu prijavu podataka o doprinosima; 3) druge prijave kada je za to zakonom ovlašten.'

**A claimant is not a pensioner.** Zakon o penzijskom i invalidskom osiguranju (13/18 to 6/26) čl. 2 tač. h: 'Korisnik penzije je osiguranik, odnosno lice kojem je priznato pravo na
penziju'. Until the decision the right is not recognised, even if the decision later recognises it from an earlier day (čl. 106 to 108). R itself calls the claimants 'budući korisnici'.

**No law authorises the application.** Read for it: L; the pension insurance law; Zakon o zdravstvenom osiguranju (30/97 to 61/22) čl. 19 tač. 10 (insured: 'korisnici penzija'), čl. 54
st. 1 (payers file) and čl. 86 st. 1 tač. 2 (the institute is the payer 'za korisnike penzija'); Zakon o doprinosima čl. 5 st. 4, which refers back to these. L čl. 16 lets the Minister
regulate the 'postupak podnošenja prijave', not who may file; R is no law.

**Reading.** 'Druge prijave kada je za to zakonom ovlašten' is read as a limit: without a law's authority the institute files no other application. The words have no other use.

Conduct: whether the institute makes out and hands in the registration form for the claimant.
-/

namespace BihLaw.Findings.Bih2562

open BihLaw

/-- A person who has asked the federal pension institute for a pension. -/
structure Claimant where
  /-- 'ispunjava uslove za sticanje prava na penziju' -/
  meetsConditions : Bool
  /-- The institute has recognised the right by a decision: from then on a 'korisnik penzije' -/
  recognised : Bool
  /-- The pensioner's application of R čl. 11 st. 2 has already been delivered electronically -/
  electronicDelivered : Bool
  /-- A law, not a bylaw, authorises the institute to file for this person (L čl. 13 st. 5 tač. 3) -/
  authorisedByLaw : Bool
  deriving Repr

/-- R čl. 11 st. 3 (quoted above).

Conditions: the person has applied (every situation here), meets the conditions, and the electronic application is not delivered yet. Compliant: the institute registers the person. -/
def registerClaimant : Norm Claimant Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
        article := "čl. 11 st. 3" }
    scope := fun s => s.meetsConditions = true ∧ s.electronicDelivered = false
    deontic := .duty fun _ files => files = true }

/-- L čl. 13 st. 5 tač. 1 and 3 (quoted above).

Conditions: the person is not a pensioner (tač. 1) and no law authorises the institute to file for them (tač. 3). Compliant: the institute does not register the person. -/
def onlyWithLaw : Norm Claimant Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 13 st. 5" }
    scope := fun s => s.recognised = false ∧ s.authorisedByLaw = false
    deontic := .duty fun _ files => files = false }

/-- A worker whose employment has ended, who meets the conditions for a pension and waits for the decision. -/
def witness : Claimant := { meetsConditions := true, recognised := false, electronicDelivered := false, authorisedByLaw := false }

theorem collide : Collide registerClaimant onlyWithLaw witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ ⟨ht, hf⟩ => Bool.noConfusion (ht.symm.trans hf)⟩

/-- A worker whose employment has ended applies for a pension, meets its conditions and waits for the decision. The rulebook has the institute register the worker for health insurance;
the law lets it file for pensioners, and for others only when a law authorises it, which none does. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict registerClaimant onlyWithLaw :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply; it does not reconcile the two. -/
theorem law_prevails (s : Claimant) (ha : onlyWithLaw.applies s) (hb : registerClaimant.applies s) : Prevails onlyWithLaw registerClaimant s :=
  (superior_beats_posterior (a := onlyWithLaw) (b := registerClaimant) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- Control: once the right is recognised, or if a law authorised the application, nothing collides. -/
theorem no_collision_otherwise (s : Claimant) (h : s.recognised = true ∨ s.authorisedByLaw = true) : ¬ Collide registerClaimant onlyWithLaw s := by
  intro hc
  obtain ⟨h₁, h₂⟩ := hc.2.1.1
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans h₁)
  | inr h => exact Bool.noConfusion (h.symm.trans h₂)

end BihLaw.Findings.Bih2562
