import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0494: transfer-pricing documentation delivered on paper on a request of 2026: allowed (RS Pravilnik o transfernim cijenama i metodama za njihovo utvrđivanje čl. 12 st. 5) vs a duty to deliver it in electronic form (RS Zakon o porezu na dobit čl. 34 st. 2, as replaced by 114/25)

Zakon o porezu na dobit (RS; Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25; 94/15 with its four
amending laws applied by hand, MH-289). Čl. 34 st. 2 was replaced by 114/25 čl. 10 ('Stav 2. mijenja se i glasi: …',
read in MH-595 in the National Assembly's adopted text of 114/25, which also replaced the words of st. 1); 114/25 'stupa
na snagu 1. januara 2026. godine' (čl. 18) and has no transitional provision and no provision on bylaws (its čl. 1–18
read). The wording before, 94/15 čl. 34 st. 2 (read on the gazette page), set no form: 'Порески обвезник дужан је да
документацију и анализе о трансферним цијенама из става 1. овог члана достави Пореској управи у року од 30 дана од дана
пријема захтјева Пореске управе за њену доставу.'; 1/17, 58/19 and 48/24 did not touch čl. 34.
The Minister of Finance's Правилник о трансферним цијенама и методама за њихово утврђивање (Službeni glasnik Republike
Srpske 47/16, the gazette page), adopted under law čl. 35 (st. 1 since 114/25: 'Ministar donosi pravilnik kojim se
uređuje primjena pravila o transfernim cijenama iz čl. 31, 32, 33. i 34. ovog zakona.'; čl. 61 tač. 4), in force on the
eighth day after its publication (čl. 14). No amending act is known: the Ministry's archived folders hold none
(`meta.json`), and the act lists of Službeni glasnik Republike Srpske 2016–2026 (`scripts/corpus/gazette_toc.py --gazette
rs --match TRANSFERN`, MH-595, 1 330 issues) list no act with 'трансферн' in its title but 47/16 itself; nine
issues that list no act stay unchecked (2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104).
Formalized in MH-595.

Law čl. 34 st. 1 (114/25): a taxpayer with transactions with related persons (loans included) 'u ukupnoj vrijednosti
većoj od 50.000 KM u poreskoj godini' must hold transfer-pricing documentation when it files its return. St. 2 (114/25):
'Poreski obveznik je dužan dokumentaciju i analize o transfernim cijenama iz stava 1. ovog člana dostaviti u elektronskom
obliku Poreskoj upravi u roku od 30 dana od dana prijema zahtjeva Poreske uprave za njihovo dostavljanje, a najkasnije, i
bez posebnog zahtjeva Poreske uprave, u roku od devet mjeseci nakon završetka poreske godine za koju se dokumentacija
priprema.'
Rulebook čl. 2 st. 1: transactions with related persons are 'контролисане трансакције'; čl. 12 st. 1: a taxpayer with
controlled transactions holds the documentation; st. 3: it delivers it 'у року од 30 дана од дана пријема захтјева
Пореске управе за њеном доставом'; st. 5: 'Документација о трансферним цијенама може бити поднесена у папирној или
електронској форми.'

Readings the proof rests on.
* Law čl. 34 st. 2 is a duty of form: delivering the documentation 'u elektronskom obliku' is part of what it requires,
  so a delivery on paper does not comply with it (whether it is also 'not delivering' for the offence of čl. 58 st. 1
  tač. 2 does not matter here).
* Rulebook čl. 12 st. 5 is a permission: 'може бити поднесена у папирној или електронској форми' allows either form.
* Zakon o poreskom postupku Republike Srpske (78/20, 37/22) čl. 21 st. 3 ('Poreski akti i podnesci u poreskom postupku
  mogu se dostavljati i podnositi u elektronskom obliku.') allows the electronic form for any submission; it gives no
  right to paper against a law that requires the electronic form, and has no clause giving it priority over other laws.

Modelling choices.
* Situation: a taxpayer asked by the Tax Administration for its transfer-pricing documentation; whether its transactions
  with related persons exceed 50.000 KM in the tax year; the day of the request (`YYYYMMDD`). The witness's request and
  delivery both fall in 2026, so no question of which wording governs a request of 2025 answered in 2026 arises.
  Conduct: whether the documentation is delivered in electronic form.
* The law's norm governs requests from 1 January 2026, when 114/25 wrote its form; the earlier wording set no form
  (`no_collision_before_2026`).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0494

/-- A request of the Tax Administration of RS for a taxpayer's transfer-pricing documentation. -/
structure Request where
  /-- The taxpayer's transactions with related persons (controlled transactions, loans included) in the tax year. -/
  relatedTransactions : Bool
  /-- They exceed 50.000 KM in total in that year (law čl. 34 st. 1 as worded by 114/25). -/
  over50000KM : Bool
  /-- The day the request is received, as `YYYYMMDD`. -/
  requestedOn : Nat
  deriving Repr

/-- How the taxpayer delivers the documentation. -/
structure Delivery where
  /-- In electronic form (otherwise on paper). -/
  electronic : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о трансферним цијенама и методама за њихово утврђивање",
    gazette := "Službeni glasnik Republike Srpske 47/16", article }

/-- Law čl. 34 st. 2 (114/25, from 1 January 2026), with st. 1: "Poreski obveznik je dužan dokumentaciju i analize o
transfernim cijenama iz stava 1. ovog člana dostaviti u elektronskom obliku Poreskoj upravi u roku od 30 dana od dana
prijema zahtjeva Poreske uprave za njihovo dostavljanje …"

Conditions encoded: transactions with related persons over 50.000 KM in the tax year (st. 1), a request received on or
after 1 January 2026. Compliant: delivery in electronic form. -/
def electronicForm : Norm Request Delivery :=
  { source := lawSrc "čl. 34 st. 2"
    scope := fun s => s.relatedTransactions = true ∧ s.over50000KM = true ∧ 20260101 ≤ s.requestedOn
    deontic := .duty fun _ d => d.electronic = true }

/-- Rulebook čl. 12 st. 5, with st. 1 and 3: "Документација о трансферним цијенама може бити поднесена у папирној или
електронској форми."

Conditions encoded: a taxpayer with controlled transactions asked for its documentation. Allowed: delivery on paper or in
electronic form. -/
def paperOrElectronic : Norm Request Delivery :=
  { source := rulebookSrc "čl. 12 st. 5"
    scope := fun s => s.relatedTransactions = true
    deontic := .permission fun _ d => d.electronic = false ∨ d.electronic = true }

/-- Witness: a company with 400.000 KM of transactions with related persons in 2025, asked on 2 March 2026. -/
def witness : Request :=
  { relatedTransactions := true, over50000KM := true, requestedOn := 20260302 }

theorem collide : Collide paperOrElectronic electronicForm witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    ⟨⟨false⟩, Or.inl rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a company in Banja Luka bought goods for 400.000 KM from its parent in 2025. On 2 March 2026 it
receives the Tax Administration's request for its transfer-pricing documentation, and on 25 March 2026 it delivers the
documentation on paper. Rulebook čl. 12 st. 5: the documentation may be submitted on paper or in electronic form, so
paper is allowed. Law čl. 34 st. 2 as worded since 1 January 2026: it must be delivered in electronic form, so the paper
delivery does not comply. The rulebook allows what the law does not. It is a bylaw of the law (adopted under čl. 35,
before 114/25) and neither yields, so no reconciling rule decides (*lex superior* names the law; *lex posterior* and
*lex specialis* do not reach across ranks). -/
theorem conflict : GenuineConflict paperOrElectronic electronicForm :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a request received before 1 January 2026 is under the earlier wording of čl. 34 st. 2, which set no form;
the collision begins with 114/25. -/
theorem no_collision_before_2026 (s : Request) (h : s.requestedOn < 20260101) :
    ¬ Collide paperOrElectronic electronicForm s := by
  intro ⟨_, ⟨⟨_, _, hd⟩, _⟩, _⟩
  omega

/-- Control: transactions with related persons of 50.000 KM or less in the year are outside law čl. 34 st. 1 and 2 as
worded by 114/25, so the law requires no form for them. -/
theorem no_collision_small (s : Request) (h : s.over50000KM = false) :
    ¬ Collide paperOrElectronic electronicForm s := by
  intro ⟨_, ⟨⟨_, ho, _⟩, _⟩, _⟩
  rw [h] at ho
  exact Bool.noConfusion ho

end BihLaw.Findings.Bih0494
