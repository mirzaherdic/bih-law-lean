import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3447, cross-check (MH-2517)

Second formalization, written without reading `BihLaw.Findings.Bih3447` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2517 and the texts in `corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona/`
and `corpus/fbih/zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine/`.

**The situation.** A person's admission to the police or a police officer's promotion is decided while criminal proceedings run against the person before
a court of the Federation, and no convicting judgment has been given.

**The question** both laws answer: do the pending proceedings, as such, bar the person now? The conduct `Ishod` is
only that. Other grounds of exclusion (a final sentence, disciplinary proceedings, exams) are left out of both
norms: they are other conditions of the same lists and neither settle nor remove this one.

**Readings.**
* "Pokrenut" / "vodi se" kazneni postupak: the act does not say from which step proceedings run. The witness has a
  confirmed indictment (the person is then "optuženi", čl. 21 tač. b, čl. 243 st. 4 ZKP FBiH), where they run on every reading.
* ZKP FBiH čl. 19 speaks of any rule under which the start of proceedings restricts "određena prava"; a bar to
  admission and to promotion is read as such a restriction. It addresses the rules that attach the consequence, so it reaches
  the body applying them, not only the criminal court.
* "Ako ovim zakonom nije drugačije određeno" (first sentence) yields only to the ZKP itself, never to a cantonal law:
  no `yields`.
* ZKP FBiH governs proceedings before the courts of the Federation (čl. 1), so proceedings elsewhere are outside its scope.
* The two laws belong to different legal orders: neither *specialis* nor *posterior* orders them, so `enacted` is not given.
-/

namespace BihLaw.Findings.Bih3447CrossCheck

open BihLaw

/-- The right the person's proceedings may restrict. -/
inductive Pravo where
  /-- Admission to the police as a police officer. -/
  | prijem
  /-- Promotion of a police officer to a higher rank. -/
  | promicanje
  /-- Any other right a rule restricts because proceedings were started. -/
  | drugo
  deriving DecidableEq

structure Slucaj where
  pravo : Pravo
  /-- Criminal proceedings were started against the person and still run. -/
  postupakSeVodi : Bool
  /-- They are conducted under the ZKP FBiH, before a court of the Federation (its čl. 1). -/
  predSudomFederacije : Bool
  /-- An offence against traffic safety. -/
  protivSigurnostiPrometa : Bool
  /-- An offence prosecuted ex officio. -/
  poSluzbenojDuznosti : Bool
  /-- The longest prison sentence prescribed for the offence, in years. -/
  zatvorDoGodina : Nat
  /-- The offence is punishable by a fine as the main penalty. -/
  novcanaKaoGlavna : Bool
  optuznicaPotvrdjena : Bool
  /-- A convicting judgment has been given, final or not. -/
  donesenaOsudjujucaPresuda : Bool

/-- Whether the pending proceedings are held against the person now. -/
inductive Ishod where
  | iskljucenZbogPostupka
  | nijeIskljucenZbogPostupka
  deriving DecidableEq

def zakonPS (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25"
    article := article }

def zkp19 : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19" }

/-- čl. 46 tač. f: "f) da protiv nje nije pokrenut kazneni postupak i da nije postala pravomoćna kazna zatvora za kazneno djelo, osim za kazneno djela protiv sigurnosti prometa …" A condition every person admitted
must meet; candidates who do not are excluded (čl. 45 st. 1). The words after "osim" are written as an
exception and read, against the conflict, as covering the proceedings too, not only the sentence. -/
def opciUvjet : Norm Slucaj Ishod :=
  { source := zakonPS "čl. 46 tač. f"
    scope := fun s => s.pravo = .prijem ∧ s.postupakSeVodi = true
    exceptions := [{ source := zakonPS "čl. 46 tač. f", holds := fun s => s.protivSigurnostiPrometa = true }]
    deontic := .duty fun _ c => c = .iskljucenZbogPostupka }

/-- čl. 47, the special condition of worthiness: "Nije dostojna za obavljanje policijskih poslova osoba protiv koje se vodi kazneni postupak za kaznena djela za koja se goni po službenoj dužnosti
…" It has no exception for traffic offences. -/
def dostojnost : Norm Slucaj Ishod :=
  { source := zakonPS "čl. 47"
    scope := fun s => s.pravo = .prijem ∧ s.postupakSeVodi = true ∧ s.poSluzbenojDuznosti = true
    deontic := .duty fun _ c => c = .iskljucenZbogPostupka }

/-- čl. 75 st. 2 tač. 3: "3. da se protiv njega ne vodi kazneni postupak ili disciplinski postupak za tešku povredu službene dužnosti". The commission recommends only an
officer who meets every criterion of st. 2, and without its recommendation there is no promotion; special promotion
asks for the same conditions (čl. 75 st. 1 tač. 3, čl. 78 st. 1). No exception, whatever the offence. -/
def promicanje : Norm Slucaj Ishod :=
  { source := zakonPS "čl. 75 st. 2 tač. 3"
    scope := fun s => s.pravo = .promicanje ∧ s.postupakSeVodi = true
    deontic := .duty fun _ c => c = .iskljucenZbogPostupka }

/-- ZKP FBiH čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
The second sentence: for these offences, while no convicting judgment has been given, the consequence has not begun,
so the person is not to be barred by the proceedings. -/
def posljedicePostupka : Norm Slucaj Ishod :=
  { source := zkp19
    scope := fun s => s.postupakSeVodi = true ∧ s.predSudomFederacije = true ∧
      (s.zatvorDoGodina ≤ 5 ∨ s.novcanaKaoGlavna = true) ∧ s.donesenaOsudjujucaPresuda = false
    deontic := .duty fun _ c => c = .nijeIskljucenZbogPostupka }

/-- An offence prosecuted ex officio, not against traffic safety, punishable by up to three years in prison; the
indictment is confirmed and there is no judgment yet. -/
def svjedok (p : Pravo) : Slucaj :=
  { pravo := p, postupakSeVodi := true, predSudomFederacije := true, protivSigurnostiPrometa := false
    poSluzbenojDuznosti := true, zatvorDoGodina := 3, novcanaKaoGlavna := false
    optuznicaPotvrdjena := true, donesenaOsudjujucaPresuda := false }

theorem zkp_vazi (p : Pravo) : posljedicePostupka.applies (svjedok p) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (show 3 ≤ 5 by decide), rfl⟩

/-- A candidate for the police charged as in `svjedok`: the police law bars the person because
proceedings run; čl. 19 ZKP FBiH says that consequence begins only with the convicting judgment. -/
theorem conflict : GenuineConflict opciUvjet posljedicePostupka := by
  refine ⟨svjedok .prijem, ⟨⟨⟨rfl, rfl⟩, by
    intro e he
    cases he with
    | head => exact Bool.false_ne_true
    | tail _ h => cases h⟩, zkp_vazi _, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = Ishod.iskljucenZbogPostupka := h₁
  have h₂ : c = Ishod.nijeIskljucenZbogPostupka := h₂
  rw [h₁] at h₂
  cases h₂

/-- The same candidate, under the condition of worthiness: the police law bars the person because
proceedings run; čl. 19 ZKP FBiH says that consequence begins only with the convicting judgment. -/
theorem conflict_dostojnost : GenuineConflict dostojnost posljedicePostupka := by
  refine ⟨svjedok .prijem, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, zkp_vazi _, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = Ishod.iskljucenZbogPostupka := h₁
  have h₂ : c = Ishod.nijeIskljucenZbogPostupka := h₂
  rw [h₁] at h₂
  cases h₂

/-- A police officer up for promotion, charged as in `svjedok`: the police law bars the person because
proceedings run; čl. 19 ZKP FBiH says that consequence begins only with the convicting judgment. -/
theorem conflict_promicanje : GenuineConflict promicanje posljedicePostupka := by
  refine ⟨svjedok .promicanje, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zkp_vazi _, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = Ishod.iskljucenZbogPostupka := h₁
  have h₂ : c = Ishod.nijeIskljucenZbogPostupka := h₂
  rw [h₁] at h₂
  cases h₂

/-- The limit of the finding: once a convicting judgment is given, čl. 19 no longer stands against the bar. -/
theorem bez_sukoba_nakon_presude (s : Slucaj) (h : s.donesenaOsudjujucaPresuda = true) :
    ¬ GenuineConflictAt promicanje posljedicePostupka s := by
  intro hg
  have := hg.1.2.1.1.2.2.2
  rw [h] at this
  cases this

/-! ## Added in the comparison (MH-2517), after the first module was opened -/

/-- When čl. 19 lets the consequences of the proceedings begin: for the offences of its second sentence with the
convicting judgment, for the others with the confirmation of the indictment. -/
def nastupile (s : Slucaj) : Prop :=
  ((s.zatvorDoGodina ≤ 5 ∨ s.novcanaKaoGlavna = true) → s.donesenaOsudjujucaPresuda = true) ∧
    (¬ (s.zatvorDoGodina ≤ 5 ∨ s.novcanaKaoGlavna = true) → s.optuznicaPotvrdjena = true)

/-- The reading the text leaves open: the police law names the proceedings and no day or stage, so čl. 19 gives the
first day of the bar. Then nothing collides, whatever the other conditions (`uvjet`) of the bar. The finding stays a
candidate for this reason. -/
theorem no_collision_if_zkp_sets_the_day (src : Source) (uvjet : Slucaj → Prop) (s : Slucaj) :
    ¬ Collide { source := src, scope := fun s => uvjet s ∧ nastupile s
                deontic := .duty fun _ c => c = .iskljucenZbogPostupka } posljedicePostupka s := by
  intro ⟨ha, hb, _⟩
  have hp := ha.1.2.1 hb.1.2.2.1
  rw [hb.1.2.2.2] at hp
  cases hp

end BihLaw.Findings.Bih3447CrossCheck
