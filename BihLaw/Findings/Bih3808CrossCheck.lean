import BihLaw.Defeasible

/-!
# BIH-3808, second formalization (MH-2566)

Written from the claim and the articles alone (docs/method/cross-check.md), without the first module or the finding's explanation.

Čl. 28 st. 2 of the state law and čl. 6 st. 2 and 3 of the Brčko law fix the entity citizenship of the same child: one who acquires
citizenship of BiH by descent or adoption (st. 1 of each) from parents or adopters with different entity citizenships. The Brčko law is
for residents of the District (čl. 1); the state law is for every child. For a child born abroad whose parents agree both laws follow the
agreement, but the Brčko law adds the consent of a child over 14.

* The state law asks for that consent where it wants it (čl. 11 st. 2, 12 st. 3, 19 st. 2, 22 st. 2: "Ako je dijete starije od 14 godina, …
  zahtijeva se njegov pristanak"), not in čl. 28, which says the child "će steći" what was agreed. So its silence is read as no such
  condition. The other reading: `no_conflict_if_consent_may_be_added`.
* **Who is over 14 here.** Full adoption ends at the age of 10 in the family laws (Brčko čl. 86 st. 1, FBiH čl. 101, RS čl. 180), so the
  witness acquires by descent and is entered late: a child of two citizens of BiH has that citizenship from birth (čl. 6 tač. a), but which
  entity's depends on the parents' agreement, which here comes when the child is 15. An adoption under foreign law is also possible.

**Priority.** The norms are of two legal orders, so *specialis* and *posterior* do not reach. The Brčko law must agree with the state law
(its čl. 1 st. 3: "Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta"; Statut
čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine").
That is an order to whoever makes the District's laws, no clause 'ako nije drugačije određeno': it puts the state norm above
(`outranks`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3808CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva"
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09"
    article }

/-- The two entities (state law čl. 2 st. 1). -/
inductive Entitet where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

/-- Where the child was born. Brčko District belongs to neither entity alone, so it is a place of its own. -/
inductive MjestoRodjenja where
  | uEntitetu (e : Entitet)
  | uDistriktu
  | uInostranstvu
  deriving Repr, DecidableEq

inductive Roditelj where
  | majka
  | otac
  deriving Repr, DecidableEq

structure Situation where
  /-- The child acquires citizenship of BiH by descent (state law čl. 6). -/
  porijeklom : Bool
  /-- The child, under 18, acquires it by full adoption (čl. 8). -/
  potpunoUsvojeno : Bool
  /-- The family lives in the District: the law is for its residents (čl. 1 st. 1, 2). -/
  prebivalisteUDistriktu : Bool
  /-- Entity citizenship of the mother or female adopter. -/
  majka : Entitet
  /-- Entity citizenship of the father or male adopter. -/
  otac : Entitet
  rodjeno : MjestoRodjenja
  /-- The entity citizenship the parents agreed on; `none`: no agreement. -/
  dogovor : Option Entitet
  /-- Age in completed years when the entity citizenship is determined. -/
  godine : Nat
  /-- The child consents. -/
  pristanak : Bool
  deriving Repr, DecidableEq

/-- State law čl. 28 st. 2 tač. b item 1: "ako je rođeno u inostranstvu, dijete će: 1) steći državljanstvo entiteta kako je to dogovoreno među
roditeljima". The conduct is the entity citizenship the child is given; `none`: none for now. -/
def asAgreedAbroad : Norm Situation (Option Entitet) :=
  { source := stateLaw "čl. 28 st. 2 tač. b"
    scope := fun s => (s.porijeklom = true ∨ s.potpunoUsvojeno = true) ∧ s.majka ≠ s.otac ∧ s.rodjeno = .uInostranstvu ∧
      s.dogovor ≠ none
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .duty fun s c => c = s.dogovor }

/-- Brčko law čl. 6 st. 2: "Ako roditelji ili usvojitelji imaju različito entitetsko državljanstvo, dijete stiče entitetsko državljanstvo
prema dogovoru roditelja ili usvojitelja, s tim da je potreban pristanak djeteta ukoliko je dijete starije od 14 godina života." Without
the consent of a child over 14 the agreed citizenship may not be given; the paragraph does not say what follows. -/
def agreedWithConsent : Norm Situation (Option Entitet) :=
  { source := brckoLaw "čl. 6 st. 2"
    scope := fun s => s.prebivalisteUDistriktu = true ∧ (s.porijeklom = true ∨ s.potpunoUsvojeno = true) ∧ s.majka ≠ s.otac ∧
      s.dogovor ≠ none
    deontic := .duty fun s c => (c = s.dogovor → 14 < s.godine → s.pristanak = true) ∧
      ((14 < s.godine → s.pristanak = true) → c = s.dogovor) }

/-- A child of 15, born abroad to parents from Brčko (mother Federation, father Republika Srpska), not yet entered. The parents agree on
the Federation; the child refuses. -/
def witness : Situation :=
  { porijeklom := true, potpunoUsvojeno := false, prebivalisteUDistriktu := true, majka := .federacija, otac := .republikaSrpska
    rodjeno := .uInostranstvu, dogovor := some .federacija, godine := 15, pristanak := false }

theorem asAgreedAbroad_witness : asAgreedAbroad.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide, rfl, by decide⟩

theorem agreedWithConsent_witness : agreedWithConsent.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, by decide⟩

theorem clash : Deontic.Clash asAgreedAbroad.deontic agreedWithConsent.deontic witness := by
  intro c ⟨h1, h2⟩
  exact absurd (h2.1 h1 (by decide)) (by decide)

/-- **The conflict.** In `witness` the state law gives the child the citizenship of the Federation as agreed; the Brčko law does not allow
that without the child's consent. -/
theorem conflict : GenuineConflict asAgreedAbroad agreedWithConsent :=
  ⟨witness, ⟨asAgreedAbroad_witness, agreedWithConsent_witness, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state norm is the one to apply where they collide; that does not cure the District's norm. -/
theorem state_prevails : Prevails asAgreedAbroad agreedWithConsent witness := by
  refine ⟨asAgreedAbroad_witness, agreedWithConsent_witness, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | posterior => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: no collision with a child of at most 14 or one who consents. -/
theorem no_collision_otherwise (s : Situation) (h : 14 < s.godine → s.pristanak = true) :
    ¬ Collide asAgreedAbroad agreedWithConsent s :=
  fun hc => hc.2.2 s.dogovor ⟨rfl, fun _ => h, fun _ => rfl⟩

/-- Control, the reading not taken: if čl. 28 leaves room for a child's refusal, nothing collides. -/
theorem no_conflict_if_consent_may_be_added :
    ¬ GenuineConflict
      { asAgreedAbroad with scope := fun s => asAgreedAbroad.scope s ∧ (14 < s.godine → s.pristanak = true) } agreedWithConsent :=
  fun ⟨s, ⟨ha, _, hc⟩, _⟩ => hc s.dogovor ⟨rfl, fun _ => ha.1.2, fun _ => rfl⟩

end BihLaw.Findings.Bih3808CrossCheck
