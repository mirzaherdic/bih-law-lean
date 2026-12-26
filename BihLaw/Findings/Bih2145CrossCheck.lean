import BihLaw.Defects

/-!
# BIH-2145, cross-check (MH-1924)

Second formalization, written without reading `BihLaw.Findings.Bih2145` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1924 and the text in `corpus/`.

**The rule.** Zakon o krivičnom postupku FBiH čl. 450 st. 1: "Ako se kod suda koji sudi samo u prvom stepenu zbog
nedovoljnog broja sudija ne može obrazovati vijeće predviđeno u članu 25. stav 5. ovog zakona, poslove iz nadležnosti tog
vijeća obavljat će vijeće neposredno višeg suda, ako odredbama st. 2. i 3. ovog člana nije drugačije određeno." The
conditions are joined: a court that tries only at first instance; a panel provided for in čl. 25 st. 5; that panel cannot
be formed for want of judges; and the business is that panel's.

**What čl. 25 provides for.** St. 1: "vijeće krivičnog odjeljenja suda sastavljeno od trojice sudija"; st. 2: "sudija
pojedinac"; st. 3: "vijeće apelacionog odjeljenja suda sastavljeno od trojice sudija"; st. 4: "vijeće krivičnog
odjeljenja sastavljeno od trojice sudija" (reopening); st. 5: "Sudija za prethodni postupak, sudija za prethodno
saslušanje, predsjednik suda i predsjednik vijeća odlučuju u slučajevima predviđenim ovim zakonom."; st. 6: "U vijeću
sastavljenom od trojice sudija, sud odlučuje o žalbama protiv rješenja kada je to određeno ovim zakonom i donosi druge
odluke izvan glavnog pretresa."

**The reading.** St. 5 names four judges who decide alone. 'Predsjednik vijeća' is one of them: the words presuppose
that panels exist, but st. 5 composes no panel and gives none any business, while čl. 450 speaks of a panel 'predviđeno'
there and of 'poslovi iz nadležnosti tog vijeća'. The law elsewhere names the panel of st. 6 (čl. 58 st. 1, 95 st. 8,
148 st. 4, 149 st. 2, 150 st. 1, 153 st. 9). Čl. 450 itself said 'stav 6.' until 9/09 čl. 141 put 'stav 5.'; čl. 25
kept its paragraphs. The controls show the rule is live with 'stav 6.', and would be live if naming the president of a
panel counted as providing for the panel.
-/

namespace BihLaw.Findings.Bih2145CrossCheck

open BihLaw

/-- The bodies čl. 25 names. -/
inductive Body where
  /-- st. 1 and 4 -/
  | vijeceKrivicnogOdjeljenja
  /-- st. 2 -/
  | sudijaPojedinac
  /-- st. 3 -/
  | vijeceApelacionogOdjeljenja
  /-- st. 5 -/
  | sudijaZaPrethodniPostupak
  /-- st. 5 -/
  | sudijaZaPrethodnoSaslusanje
  /-- st. 5 -/
  | predsjednikSuda
  /-- st. 5 -/
  | predsjednikVijeca
  /-- st. 6: decides appeals against decisions and makes other decisions outside the main hearing -/
  | vijeceIzvanGlavnogPretresa
  deriving DecidableEq, Repr

/-- The bodies each paragraph of čl. 25 provides for. -/
def providedIn : Nat → List Body
  | 1 => [.vijeceKrivicnogOdjeljenja]
  | 2 => [.sudijaPojedinac]
  | 3 => [.vijeceApelacionogOdjeljenja]
  | 4 => [.vijeceKrivicnogOdjeljenja]
  | 5 => [.sudijaZaPrethodniPostupak, .sudijaZaPrethodnoSaslusanje, .predsjednikSuda, .predsjednikVijeca]
  | 6 => [.vijeceIzvanGlavnogPretresa]
  | _ => []

/-- The number of judges of a panel ('sastavljeno od trojice sudija'); `none` for a judge who decides alone. -/
def panelSize : Body → Option Nat
  | .vijeceKrivicnogOdjeljenja => some 3
  | .vijeceApelacionogOdjeljenja => some 3
  | .vijeceIzvanGlavnogPretresa => some 3
  | _ => none

/-- What is to be decided. -/
inductive Business where
  /-- detention after the indictment is submitted (čl. 450 st. 2) -/
  | pritvorPoslijeOptuznice
  /-- a request to reopen the proceedings (čl. 450 st. 3) -/
  | ponavljanjePostupka
  /-- an appeal against a decision, or another decision outside the main hearing -/
  | drugo
  deriving DecidableEq, Repr

structure Situation where
  /-- 'sud koji sudi samo u prvom stepenu' -/
  onlyFirstInstance : Bool
  /-- the judges the court has who can sit -/
  judges : Nat
  business : Business
  /-- the body within whose competence the business falls -/
  competent : Body
  deriving DecidableEq, Repr

/-- Who does the business. -/
inductive Conduct where
  | vijeceNeposrednoVisegSuda
  | istiSud
  deriving DecidableEq, Repr

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article }

/-- St. 2: after the indictment is submitted the president of the panel or the judge decides on detention. -/
def stav2 : Exception Situation where
  source := zkp "čl. 450 st. 2"
  holds s := s.business = .pritvorPoslijeOptuznice

/-- St. 3: a judge of the first-instance court decides on a request to reopen. -/
def stav3 : Exception Situation where
  source := zkp "čl. 450 st. 3"
  holds s := s.business = .ponavljanjePostupka

/-- Čl. 450 st. 1 with the panels `provided` by the paragraph it names: some panel provided there cannot be formed because
the court has fewer judges than it needs, and the business is within its competence. -/
def substitutePanel (provided : Body → Prop) : Norm Situation Conduct where
  source := zkp "čl. 450 st. 1"
  scope s := s.onlyFirstInstance = true ∧
    ∃ v n, provided v ∧ panelSize v = some n ∧ s.judges < n ∧ s.competent = v
  exceptions := [stav2, stav3]
  deontic := .duty fun _ c => c = .vijeceNeposrednoVisegSuda

/-- Čl. 450 st. 1 as written: 'vijeće predviđeno u članu 25. stav 5.'. -/
def asWritten : Norm Situation Conduct := substitutePanel (· ∈ providedIn 5)

/-- St. 5 provides for no body composed as a panel. -/
theorem no_panel_in_stav_5 : ∀ v ∈ providedIn 5, panelSize v = none := by decide

/-- However few judges a court has, no panel 'predviđeno u članu 25. stav 5.' is one it cannot form: there is none. -/
theorem defect : DeadRule asWritten := by
  intro s ⟨_, v, n, hv, hn, _⟩
  rw [no_panel_in_stav_5 v hv] at hn
  cases hn

/-- A municipal court with two judges who can sit, and an appeal for the panel of čl. 25 st. 6. -/
def smallCourt : Situation := ⟨true, 2, .drugo, .vijeceIzvanGlavnogPretresa⟩

/-- Control: with 'stav 6.', as before 9/09, the rule governs `smallCourt`. -/
theorem live_with_stav_6 : ¬ DeadRule (substitutePanel (· ∈ providedIn 6)) :=
  not_deadRule_of_scope (s := smallCourt)
    ⟨rfl, .vijeceIzvanGlavnogPretresa, 3, List.Mem.head _, rfl, by decide, rfl⟩

/-- Control: if naming 'predsjednik vijeća' counted as providing for the panel he or she presides over (the trial panel of
st. 1), the rule would be live. The defect rests on 'predviđeno' meaning a panel the paragraph itself lays down. -/
theorem live_if_president_implies_panel :
    ¬ DeadRule (substitutePanel fun v => v ∈ providedIn 5 ∨ v = .vijeceKrivicnogOdjeljenja) :=
  not_deadRule_of_scope (s := ⟨true, 2, .drugo, .vijeceKrivicnogOdjeljenja⟩)
    ⟨rfl, .vijeceKrivicnogOdjeljenja, 3, Or.inr rfl, rfl, by decide, rfl⟩

end BihLaw.Findings.Bih2145CrossCheck
