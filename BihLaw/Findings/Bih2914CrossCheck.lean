import BihLaw.Defeasible

/-!
# BIH-2914, cross-check (MH-2737): a weapon bought or sold without an approval in Kanton Sarajevo

Second formalization, made from the claim and the articles alone (`docs/method/cross-check.md`).

* Kanton Sarajevo, Zakon o nabavljanju, držanju i nošenju oružja i municije (18/26) čl. 75 st. 1: 'Novčanom kaznom ili
  kaznom zatvora od šest mjeseci do tri godine kaznit će se za krivično djelo: a) ko bez odobrenja nabavi, drži ili nosi
  vatreno oružje kategorije A, A1 i B …; b) ko proda vatreno oružje kategorije A, A1 i B pravnom licu, obrtniku ili
  fizičkom licu koji nemaju odobrenje za nabavljanje te vrste oružja …'.
* FBiH Krivični zakon čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje … ili ko
  neovlašćeno drži vatreno oružje … čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri
  godine'; čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana …'.
-/

namespace BihLaw.Findings.Bih2914CrossCheck

/-- What the person did with the weapon. -/
inductive Radnja where
  | nabavi | drzi | nosi | proda | izradi
  deriving DecidableEq, Repr

/-- Categories of čl. 6 of the cantonal law; A is 'zabranjeno oružje'. -/
inductive Kategorija where
  | A | A1 | B | C | D
  deriving DecidableEq, Repr

/-- An offender before a court of the Federation, found guilty of one act in Kanton Sarajevo. -/
structure Slucaj where
  radnja : Radnja
  kategorija : Kategorija
  /-- The object is 'vatreno oružje' (čl. 5 of the cantonal law). -/
  vatrenoOruzje : Bool
  /-- The offender has the approval (or weapon document) the act needs. -/
  odobrenje : Bool
  /-- For a sale: the buyer has an approval for this kind of weapon. -/
  kupacImaOdobrenje : Bool
  /-- One of the services čl. 3 of the cantonal law leaves out, acting under its own rules. -/
  izuzetaSluzba : Bool
  /-- An adult natural person (KZ čl. 43 st. 3 and Glava XIV: no prison for children or legal persons). -/
  punoljetnoFizickoLice : Bool
  /-- A case of KZ čl. 50: the law allows a milder sentence, or the court has found particularly mitigating circumstances. -/
  ublazavanje : Bool

/-- The main sentence. -/
inductive Kazna where
  | novcana (km : Nat)
  | zatvor (dana : Nat)
  deriving DecidableEq, Repr

/-- 'neovlašćeno': without the approval the weapons law asks for; a sale also to a buyer without one (cantonal čl. 30
st. 4, 64 st. 2 forbid it). -/
def neovlasceno (s : Slucaj) : Prop :=
  s.izuzetaSluzba = false ∧
    (s.odobrenje = false ∨ (s.radnja = .proda ∧ s.kupacImaOdobrenje = false))

/-- Conditions of čl. 75 st. 1 tač. a) and b) (tač. c, lending, is outside the claim), with the exemption of čl. 3. -/
def uvjetiKantona (s : Slucaj) : Prop :=
  s.izuzetaSluzba = false ∧ s.vatrenoOruzje = true ∧
    (s.kategorija = .A ∨ s.kategorija = .A1 ∨ s.kategorija = .B) ∧
    (((s.radnja = .nabavi ∨ s.radnja = .drzi ∨ s.radnja = .nosi) ∧ s.odobrenje = false) ∨
      (s.radnja = .proda ∧ s.kupacImaOdobrenje = false))

/-- Conditions of KZ čl. 371 st. 1: any unauthorised making, sale or acquisition of a firearm; holding only where citizens
may not acquire the weapon at all (category A). Carrying is not named. -/
def uvjetiKZ (s : Slucaj) : Prop :=
  s.punoljetnoFizickoLice = true ∧ s.vatrenoOruzje = true ∧ neovlasceno s ∧
    (s.radnja = .izradi ∨ s.radnja = .proda ∨ s.radnja = .nabavi ∨
      (s.radnja = .drzi ∧ s.kategorija = .A))

/-- The canton's sentences: a fine (within KZ čl. 47 st. 3, 1.000 to 100.000 KM, which čl. 14 st. 1 extends to cantonal
offences) or prison of six months (180 days) to three years (1095 days). -/
def kazneKantona : Kazna → Prop
  | .novcana km => 1000 ≤ km ∧ km ≤ 100000
  | .zatvor d => 180 ≤ d ∧ d ≤ 1095

/-- The code's sentences: prison only. From 30 days (čl. 43 st. 1); the ceiling is that of čl. 371 st. 2 (ten years, a
'veća količina'), so the duty is no stricter than st. 1 and st. 2 together and nothing turns on the quantity. -/
def kazneKZ : Kazna → Prop
  | .novcana _ => False
  | .zatvor d => 30 ≤ d ∧ d ≤ 3650

def izvorKanton : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 75 st. 1 tač. a, b" }

def izvorKZ : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 371 st. 1, čl. 43 st. 1" }

/-- Čl. 75 st. 1: 'Novčanom kaznom ili kaznom zatvora …': the court may choose the fine. In force on 15 May 2026. -/
def kanton : Norm Slucaj Kazna :=
  { source := izvorKanton, enacted := 20260515, scope := uvjetiKantona
    deontic := .permission fun _ k => kazneKantona k }

/-- KZ čl. 50 with 51 st. 1 tač. f): with mitigation a fine may replace prison laid down without a minimum. -/
def ublazavanjeKZ : Exception Slucaj :=
  { source := { izvorKZ with article := "čl. 50, čl. 51 st. 1 tač. f" }, holds := fun s => s.ublazavanje = true }

/-- KZ čl. 371 st. 1: 'kaznit će se kaznom zatvora'. In force since 1 August 2003 (čl. 421). -/
def kz : Norm Slucaj Kazna :=
  { source := izvorKZ, enacted := 20030801, scope := uvjetiKZ, exceptions := [ublazavanjeKZ]
    deontic := .duty fun _ k => kazneKZ k }

/-- An adult buys a category B pistol in Sarajevo with no approval; no mitigating circumstances. -/
def kupac : Slucaj :=
  { radnja := .nabavi, kategorija := .B, vatrenoOruzje := true, odobrenje := false, kupacImaOdobrenje := false
    izuzetaSluzba := false, punoljetnoFizickoLice := true, ublazavanje := false }

/-- The same person sells it to someone who has no approval either. -/
def prodavac : Slucaj := { kupac with radnja := .proda }

/-- An unauthorised maker: under the code alone. -/
def izradjivac : Slucaj := { kupac with radnja := .izradi }

theorem kz_vazi {s : Slucaj} (h : uvjetiKZ s) (hu : s.ublazavanje = false) : kz.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [kz, List.mem_singleton] at he
  subst he
  simp [ublazavanjeKZ, hu]

theorem nerijeseno : ¬ Settled kanton kz ∧ ¬ Settled kz kanton :=
  unsettled_of_order_ne (by simp [kanton, kz, izvorKanton, izvorKZ]) (fun h => h) (fun h => h)

/-- **The conflict.** The buyer without an approval falls under čl. 75 st. 1 tač. a) (acquires, category B, no approval)
and under KZ čl. 371 st. 1 (acquires a firearm without authority). The cantonal law lets the court fine them 5.000 KM; the
code allows prison only. The two laws belong to two legal orders and neither gives way, so no rule settles it. -/
theorem conflict : GenuineConflict kanton kz :=
  ⟨kupac, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, uvjetiKantona, kupac]),
      kz_vazi (by simp [uvjetiKZ, neovlasceno, kupac]) rfl,
      .novcana 5000, by simp [kazneKantona], by simp [kazneKZ]⟩, nerijeseno⟩

/-- The same for the seller (tač. b). -/
theorem conflict_prodaja : GenuineConflict kanton kz :=
  ⟨prodavac, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, uvjetiKantona, prodavac, kupac]),
      kz_vazi (by simp [uvjetiKZ, neovlasceno, prodavac, kupac]) rfl,
      .novcana 5000, by simp [kazneKantona], by simp [kazneKZ]⟩, nerijeseno⟩

/-- The other end: the code allows 60 days of prison, which the canton's band (from six months) does not. -/
theorem najniza_kazna : ∃ k, kazneKZ k ∧ ¬ kazneKantona k :=
  ⟨.zatvor 60, by simp [kazneKZ], by simp [kazneKantona]⟩

/-- Control: with mitigation (KZ čl. 50, 51) the code itself allows a fine and nothing collides. -/
theorem bez_sukoba_uz_ublazavanje (s : Slucaj) (h : s.ublazavanje = true) : ¬ GenuineConflictAt kanton kz s :=
  not_genuine_of_defeated (Or.inr ⟨ublazavanjeKZ, by simp [kz], h⟩)

/-! ## Controls: two offences; one legal order -/

/-- The bands as duties on two sentences, one for each of two offences (KZ čl. 54 st. 1). -/
def kantonZasebno : Norm Slucaj (Kazna × Kazna) :=
  { source := izvorKanton, scope := uvjetiKantona, deontic := .duty fun _ k => kazneKantona k.1 }
def kzZasebno : Norm Slucaj (Kazna × Kazna) :=
  { source := izvorKZ, scope := uvjetiKZ, deontic := .duty fun _ k => kazneKZ k.2 }

/-- Control: if the act were two offences, each band would bound its own sentence. -/
theorem bez_sukoba_ako_su_dva_djela : ¬ GenuineConflict kantonZasebno kzZasebno := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h (.novcana 5000, .zatvor 60) ⟨by simp [kazneKantona], by simp [kazneKZ]⟩

def kantonUIstomPoretku : Norm Slucaj Kazna :=
  { kanton with source := { izvorKanton with jurisdiction := .fbih } }

/-- Control: were both provisions of one legal order, the later cantonal law would prevail (the code is not narrower: it
also reaches the unauthorised maker). So the finding rests on canton and Federation being two orders. -/
theorem rijeseno_u_jednom_poretku : Settled kantonUIstomPoretku kz := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [kantonUIstomPoretku, kz, izvorKanton, izvorKZ],
    by simp [kz], by simp [kantonUIstomPoretku, kanton, kz]⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have := h.2.2.1 izradjivac (by simp [kz, uvjetiKZ, neovlasceno, izradjivac, kupac])
    simp [kantonUIstomPoretku, kanton, uvjetiKantona, izradjivac, kupac] at this
  | posterior => exact absurd h.2.2.2.2 (by simp [kantonUIstomPoretku, kanton, kz])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by simp [kz, izvorKZ])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2914CrossCheck
