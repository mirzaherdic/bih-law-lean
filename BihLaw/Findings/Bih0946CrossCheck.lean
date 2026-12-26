import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0946, cross-check (MH-1202)

Second formalization, written without reading `BihLaw.Findings.Bih0946` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina/` (whole act),
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/` (čl. 1–4, 40,
99–103, 116a), `corpus/canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (čl. 139, 177) and
`corpus/fbih/krivicni-zakon-federacije-bosne-i-hercegovine/` (čl. 2, 4, 21).

**The law.**

* TK law on legalisation čl. 6 st. 1 forbids connecting an unlawfully built building; st. 2: "Iznimno, vlasniku izgrađene
  građevine, koji je u roku iz članka 5. stavak (1) ovog zakona, podnio zahtjev za legalizaciju, dozvolit će se
  privremeno priključenje na električnu mrežu, javni vodovod, kanalizaciju i drugu komunalnu infrastrukturu, ukoliko su
  instalacije … u tehnički ispravnom stanju, a vlasnik … potpiše izjavu, ovjerenu kod nadležnog organa …"; st. 3: with a
  confirmation that the building is on the 2022 orthophoto images (or, until they are published, that it was begun before
  the law); st. 4: the service providers assess the installations.
* FBiH law čl. 100 st. 2: "Odgovorno lice u pravnom licu koje odobri priključenje bespravno sagrađenog objekta (objekta
  izgrađenog bez odobrenja nadležnog organa) na javnu mrežu vodovoda, kanalizacije ili elektromrežu kaznit će se kaznom
  zatvora u trajanju od jedne do tri godine."

**Readings.**

* The federal offence has no exception for a temporary connection or a pending request. A request does not make the
  building one built with a permit: only the 'rješenje o naknadnom odobrenju za građenje' has the effect of a permit
  (TK čl. 12 st. 3).
* Does čl. 100 st. 2 reach buildings whose permits are cantonal or municipal? The law regulates planning 'na nivou
  Federacije', but čl. 1 lists the penalties for legal and natural persons as a subject of its own, and čl. 100 st. 2 defines
  its object by the lack of a permit of the 'nadležni organ', any competent body, where other articles say
  'Ministarstvo' (čl. 99, 102). Its čl. 116a obliges the cantons to align their laws with it. So it is read as written:
  every building without a permit. If it reached only buildings the Federal Ministry permits (čl. 40), the collision
  would be left to those; the doubt belongs in the explanation.
* A crime is an unlawful act (KZ FBiH čl. 21: 'protupravno djelo'). That a court might excuse a person who followed the
  cantonal law does not reconcile the two: a cantonal law cannot make lawful what the federal law punishes.
* **Corrected after the comparison.** The blind version (commit 948819542) had no exception for electricity, and its witness was
  the electricity network. The finding's explanation pointed to the FBiH Zakon o električnoj energiji (60/23), which was then
  read: čl. 78 st. 1 forbids connecting a building without a permit, st. 2 tač. b lets the operator connect it temporarily
  "ako je izgrađeni objekat u postupku legalizacije", with a certificate of the body competent for building permits. That law
  is of the same order and rank as čl. 100 st. 2, later, and special to electricity. It takes the case out of the offence
  (`BihLaw.Findings.Bih0946.electricity_settled`, MH-1802; MH-1202 had left that open); it is written as an exception, so that nothing
  proved rests on electricity. The witness is now water.
* 'Dozvolit će se' is a duty to allow, so also a permission to approve: modelled as the permission. The addressee is the
  person who approves for the provider, a legal person (čl. 6 st. 4 'pravni subjekti ovlašteni za pružanje usluga').
-/

namespace BihLaw.Findings.Bih0946CrossCheck

open BihLaw

/-- The network the building is to be connected to. -/
inductive Mreza where
  | elektricna
  | vodovod
  | kanalizacija
  | drugaKomunalna
  deriving Repr, DecidableEq

/-- A request to connect a building in Tuzlanski kanton, before the person who decides on it for the provider. -/
structure Situation where
  /-- begun or finished without a building permit in force, or departing from it (TK čl. 2) -/
  bespravnoIzgradjena : Bool
  /-- built without any permit of the competent body (FBiH čl. 100 st. 2) -/
  bezOdobrenja : Bool
  /-- the legalisation request was made in the period of čl. 5 st. 1 (TK čl. 6 st. 2) -/
  zahtjevURoku : Bool
  /-- the installations are in working order, as assessed by the provider (TK čl. 6 st. 2, 4) -/
  instalacijeIspravne : Bool
  /-- the owner signed the certified statement agreeing to disconnection (TK čl. 6 st. 2) -/
  ovjerenaIzjava : Bool
  /-- the body's confirmation of the orthophoto images, or of the time of building (TK čl. 6 st. 3) -/
  potvrdaOrgana : Bool
  /-- the network -/
  mreza : Mreza
  /-- the one who decides is the responsible person in a legal person (FBiH čl. 100 st. 2; KZ FBiH čl. 2 st. 6) -/
  odgovornoLiceUPravnomLicu : Bool
  deriving Repr, DecidableEq

/-- The decision on the connection. -/
inductive Odluka where
  | odobriPrivremeno
  | odobriTrajno
  | odbije
  deriving Repr, DecidableEq

/-- TK čl. 6 st. 2 with st. 3: temporary connection 'dozvolit će se' to the owner of an unlawfully built building with a
timely request, installations in order, the certified statement and the body's confirmation. All networks. -/
def tk6 : Norm Situation Odluka :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
        gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article := "čl. 6 st. 2" },
    scope := fun s => s.bespravnoIzgradjena = true ∧ s.zahtjevURoku = true ∧ s.instalacijeIspravne = true ∧
      s.ovjerenaIzjava = true ∧ s.potvrdaOrgana = true,
    deontic := .permission fun _ c => c = .odobriPrivremeno }

/-- FBiH čl. 100 st. 2: the responsible person in a legal person may not approve ('koje odobri … kaznit će se') the
connection, of whatever duration, of a building without a permit to the water, sewer or electricity network. Exception (added
after the comparison): the temporary electricity connection of a building being legalised (Zakon o električnoj energiji
čl. 78 st. 2 tač. b). -/
def fbih100 : Norm Situation Odluka :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
        article := "čl. 100 st. 2" },
    scope := fun s => s.odgovornoLiceUPravnomLicu = true ∧ s.bezOdobrenja = true ∧
      (s.mreza = .vodovod ∨ s.mreza = .kanalizacija ∨ s.mreza = .elektricna),
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law,
            act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 60/23", article := "čl. 78 st. 2 tač. b" },
         holds := fun s => s.mreza = .elektricna ∧ s.zahtjevURoku = true ∧ s.potvrdaOrgana = true }],
    deontic := .duty fun _ c => c = .odbije }

/-- Wherever both govern they collide: what one allows the other punishes. -/
theorem collide_of_applies {s : Situation} (h₁ : tk6.applies s) (h₂ : fbih100.applies s) : Collide tk6 fbih100 s :=
  ⟨h₁, h₂, .odobriPrivremeno, rfl, fun h => by cases h⟩

/-- A building without a permit, all conditions of čl. 6 st. 2 and 3 met, before the provider's responsible person. -/
def slucaj (m : Mreza) : Situation := ⟨true, true, true, true, true, true, m, true⟩

/-- The public water supply and the sewer. -/
theorem collide_mreze (m : Mreza) (h : m = .vodovod ∨ m = .kanalizacija) : Collide tk6 fbih100 (slucaj m) := by
  refine collide_of_applies (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩) ⟨⟨rfl, rfl, ?_⟩, ?_⟩
  · rcases h with h | h
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
  · intro e he
    rw [List.mem_singleton.mp he]
    rintro ⟨hm, _⟩
    have hm' : m = .elektricna := hm
    rw [hm'] at h
    rcases h with h | h <;> cases h

/-- The owner of a house built without a permit has asked for legalisation in time, the installations are in order, the
certified statement is signed and the body has confirmed the orthophoto images. The responsible person of the water
utility approves the temporary connection. The cantonal law says it is to be allowed; the federal law punishes that person
with one to three years in prison. The laws belong to different legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict tk6 fbih100 :=
  ⟨slucaj .vodovod, collide_mreze _ (Or.inl rfl),
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Electricity: with the later electricity law as an exception, nothing collides. -/
theorem no_collision_elektricna {s : Situation} (h : s.mreza = .elektricna) : ¬ Collide tk6 fbih100 s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.mpr rfl) ⟨h, hc.1.1.2.1, hc.1.1.2.2.2.2⟩

/-- Other communal infrastructure (heating, gas) is not in the federal offence. -/
theorem no_collision_druga {s : Situation} (h : s.mreza = .drugaKomunalna) : ¬ Collide tk6 fbih100 s := by
  intro hc
  have h' := hc.2.1.1.2.2
  rw [h] at h'
  rcases h' with h' | h' | h' <;> cases h'

/-- A building that has a permit and only departs from it is not the 'objekat izgrađen bez odobrenja nadležnog organa'. -/
theorem no_collision_odstupanje {s : Situation} (h : s.bezOdobrenja = false) : ¬ Collide tk6 fbih100 s := by
  intro hc
  have h' := hc.2.1.1.2.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0946CrossCheck
