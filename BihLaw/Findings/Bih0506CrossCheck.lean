import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0506, cross-check (MH-582)

Second formalization, written without reading `BihLaw.Findings.Bih0506` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22):

* čl. 5: "Naftnim derivatima … smatraju se: a) motorni benzini, uključujući i bezolovni, …; b) dizel goriva i
  ostala plinska ulja; … e) tečni naftni plin za pogon motornih vozila."
* čl. 35 st. 1: "Putarina kao vrsta indirektnog poreza plaća se na biogoriva i biotečnosti iz člana 4. stav (1)
  tačka g) ovog zakona i na naftne derivate iz člana 5. stav (1) tač. a), b) i e) ovog zakona."
* čl. 35 st. 2 (as 91/17 wrote it): "Putarina iz stava (1) ovog člana plaća se u iznosu: a) 0,15 KM po litru
  proizvoda, odnosno kilogramu tečnog naftnog plina za puteve i b) 0,25 KM po litru proizvoda, odnosno kilogramu
  tečnog naftnog plina za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva, od čega se 0,20 KM
  odnosi na izgradnju autoputeva, a 0,05 za izgradnju i rekonstrukciju drugih puteva."
* čl. 36 st. 1: "Putarina se ne plaća na dizel-gorivo koje se koristi za potrebe rudnika, termoelektrana i
  željeznica (za pogon šinskih vozila), u količini koju odobri Upravni odbor …". An exception.

**Bylaw.** Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 50/09, 80/11,
48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22):

* čl. 59 st. 1: "Putarina kao vrsta indirektnog poreza, plaća se na derivate nafte iz člana 3. i člana 4. ovog
  Pravilnika." (čl. 3: motor petrol, leaded and unleaded, "u smislu člana 5. tačka a) Zakona"; čl. 4: diesel and
  other gas oils, "u smislu člana 5. tačka b) Zakona").
* čl. 59 st. 2: "Na derivate nafte iz stava (1) ovog člana putarina se obračunava i plaća i to: a) putarina za
  puteve u iznosu od 0,15 KM po jednom litru i b) putarina za izgradnju autoputeva u iznosu od 0,10 KM po jednom
  litru."
* čl. 60–64 apply the diesel exemption of the law's čl. 36 st. 1 (an exception to čl. 59 as well).
* čl. 66a st. 2 tač. k (the stock list on the day 91/17 began to apply) names "cestarina za izgradnju autocesta
  i za izgradnju i rekonstrukciju drugih cesta od 0,25 KM po litru … obračunata u skladu sa Zakonom iz stava (1)
  ovog člana", and tač. j the 0,10 KM "obračunata prema ranije važećim propisima": the bylaw itself treats
  0,10 KM as the former amount. Čl. 66a is a transitional list, not an exception to čl. 59; čl. 59 st. 2 was not
  amended after 91/17 (85/17, 4/18, 3/21, 62/21, 85/22 leave it).

*Reading.* Both provisions fix the amount of putarina per litre of motor petrol and diesel: the law 0,15 + 0,25
KM, the bylaw 0,15 + 0,10 KM. The second component differs (0,25 against 0,10 KM; even the law's motorway part
alone, 0,20 KM, is not 0,10), and so does the total (0,40 against 0,25 KM, `totals_differ`): no amount honours
both. Two duties, in fening per litre. Both texts are the consolidated versions in force on the same day; no
temporal question.

**Conduct.** The putarina calculated and paid on one litre, per component.
-/

namespace BihLaw.Findings.Bih0506CrossCheck

open BihLaw

inductive Product where
  | petrol
  | diesel
  | lpg
  | biofuel
  | other
  deriving Repr, DecidableEq

/-- A litre of a product released for consumption. -/
structure Situation where
  product : Product
  /-- diesel used by mines, thermal power plants or railways within the quantity the Upravni odbor approved
  (law čl. 36 st. 1, bylaw čl. 60) -/
  exemptDiesel : Bool
  deriving Repr, DecidableEq

/-- Putarina per litre, in fening. -/
structure Conduct where
  /-- the component for roads (law čl. 35 st. 2 tač. a, bylaw čl. 59 st. 2 tač. a) -/
  roads : Nat
  /-- the component for motorways (law čl. 35 st. 2 tač. b, bylaw čl. 59 st. 2 tač. b) -/
  motorways : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

def lawExemption : Exception Situation :=
  { source := zakon "čl. 36 st. 1",
    holds := fun s => s.product = .diesel ∧ s.exemptDiesel = true }

def bylawExemption : Exception Situation :=
  { source := pravilnik "čl. 60 st. 1",
    holds := fun s => s.product = .diesel ∧ s.exemptDiesel = true }

/-- Law čl. 35 st. 1 and 2: on biofuels and on petrol, diesel and LPG, "a) 0,15 KM po litru … za puteve i b)
0,25 KM po litru … za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva". Exception: čl. 36
st. 1. -/
def lawRate : Norm Situation Conduct :=
  { source := zakon "čl. 35 st. 2 tač. b",
    scope := fun s => s.product = .petrol ∨ s.product = .diesel ∨ s.product = .lpg ∨ s.product = .biofuel,
    exceptions := [lawExemption],
    deontic := .duty fun _ c => c.roads = 15 ∧ c.motorways = 25 }

/-- Bylaw čl. 59 st. 1 and 2: on petrol (čl. 3) and diesel (čl. 4), "a) putarina za puteve u iznosu od 0,15 KM
po jednom litru i b) putarina za izgradnju autoputeva u iznosu od 0,10 KM po jednom litru". Exception: čl. 60. -/
def bylawRate : Norm Situation Conduct :=
  { source := pravilnik "čl. 59 st. 2 tač. b",
    scope := fun s => s.product = .petrol ∨ s.product = .diesel,
    exceptions := [bylawExemption],
    deontic := .duty fun _ c => c.roads = 15 ∧ c.motorways = 10 }

def witness : Situation := { product := .petrol, exemptDiesel := false }

theorem law_applies (s : Situation) (h : lawRate.scope s) (hp : s.product ≠ .diesel) :
    lawRate.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [lawRate, List.mem_singleton] at he
  subst he
  exact fun hx => hp hx.1

theorem bylaw_applies (s : Situation) (h : bylawRate.scope s) (hp : s.product ≠ .diesel) :
    bylawRate.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [bylawRate, List.mem_singleton] at he
  subst he
  exact fun hx => hp hx.1

/-- No amount is 25 and 10 fening at once. -/
theorem clash (s : Situation) : Deontic.Clash lawRate.deontic bylawRate.deontic s := by
  intro c ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- The totals differ too: 40 fening a litre under the law, 25 under the bylaw. -/
theorem totals_differ (c d : Conduct) (hc : c.roads = 15 ∧ c.motorways = 25)
    (hd : d.roads = 15 ∧ d.motorways = 10) : c.roads + c.motorways ≠ d.roads + d.motorways := by
  rw [hc.1, hc.2, hd.1, hd.2]; decide

theorem unsettled : ¬ Settled lawRate bylawRate ∧ ¬ Settled bylawRate lawRate :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a litre of unleaded motor petrol. The law (čl. 35 st. 2, since 91/17) charges 0,15 KM for
roads and 0,25 KM for motorways and other roads; the bylaw (čl. 59 st. 2) 0,15 KM and 0,10 KM for motorways.
No payment meets both. A bylaw against its law: genuine. -/
theorem conflict : GenuineConflict lawRate bylawRate :=
  ⟨witness,
    ⟨law_applies witness (Or.inl rfl) (by decide), bylaw_applies witness (Or.inl rfl) (by decide),
      clash witness⟩,
    unsettled⟩

/-- Control: diesel within the approved quantity for mines, power plants or railways is free of putarina under
both (law čl. 36 st. 1, bylaw čl. 60); no collision. -/
theorem no_collision_exempt_diesel :
    ¬ Collide lawRate bylawRate { product := .diesel, exemptDiesel := true } :=
  fun h => h.1.2 lawExemption (List.mem_singleton.mpr rfl) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0506CrossCheck
