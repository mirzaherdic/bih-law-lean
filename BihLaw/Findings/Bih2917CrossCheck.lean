import BihLaw.Defeasible

/-!
# BIH-2917, cross-check (MH-2737): the ban on the activity for a repeated weapons misdemeanour in Kanton Sarajevo

Second formalization, made from the claim and the articles alone (`docs/method/cross-check.md`).

* Kanton Sarajevo, Zakon o nabavljanju, držanju i nošenju oružja i municije (18/26) čl. 79 st. 4: '… a za ponovljene
  prekršaje iz stava (1) tač. b), c), d), g), k), n), r), s), t), u), v), z), aa), bb), cc), dd) i ee) obavezno se izriče i
  zaštitna mjera zabrane vršenja djelatnosti u trajanju do šest mjeseci' (st. 3, for a first one: 'može se izreći').
* FBiH Zakon o prekršajima čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje … djelatnosti … ako je
  počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši
  takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti'; st. 4: 'Sud može zabraniti
  okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci …'; čl. 12 st. 2: bodies that lay down
  misdemeanours may do so only 'u granicama koje određuje ovaj zakon'; čl. 113 st. 2: 'U slučaju da su drugi zakoni u
  Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
-/

namespace BihLaw.Findings.Bih2917CrossCheck

inductive Okrivljeni where
  | pravnoLice
  /-- 'obrtnik' is a natural person (čl. 5 of the cantonal law). -/
  | obrtnik
  deriving DecidableEq, Repr

/-- A court that finds an offender responsible for a misdemeanour of čl. 79 st. 1. -/
structure Slucaj where
  okrivljeni : Okrivljeni
  /-- The item of čl. 79 st. 1. -/
  tacka : String
  ponovljen : Bool
  /-- Committed in carrying on the activity. -/
  vrseciDjelatnost : Bool
  /-- The court has found that going on with the activity could lead to new misdemeanours: what the court found in the
  case, not whether it is so. -/
  sudUtvrdioOpasnost : Bool

/-- Whether the court imposes the ban on the activity. -/
inductive Odluka where
  | izreciZabranu | neIzreci
  deriving DecidableEq, Repr

/-- The items for which čl. 79 st. 4 makes the ban obligatory. -/
def tackeStava4 : List String :=
  ["b", "c", "d", "g", "k", "n", "r", "s", "t", "u", "v", "z", "aa", "bb", "cc", "dd", "ee"]

/-- Čl. 79 st. 4, second half: a repeated misdemeanour of a listed item; 'obavezno se izriče'. -/
def kanton : Norm Slucaj Odluka :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law
                act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
                gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 79 st. 4" }
    enacted := 20260515
    scope := fun s => s.ponovljen = true ∧ s.tacka ∈ tackeStava4
    deontic := .duty fun _ c => c = .izreciZabranu }

def izvorZP : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 3, 4, čl. 12 st. 2, čl. 113 st. 2" }

/-- When čl. 32 lets the court ban at all: a legal person (st. 4) without more; a natural person (st. 3) only on both of its
conditions. -/
def smijeZabraniti (s : Slucaj) : Prop :=
  s.okrivljeni = .pravnoLice ∨ (s.vrseciDjelatnost = true ∧ s.sudUtvrdioOpasnost = true)

/-- Čl. 32 st. 3 and 4: 'Sud može' leaves the court to impose the ban, where it may, or not. It governs every misdemeanour
in the Federation (čl. 1). Čl. 113 st. 2 puts it before other laws in the Federation (`overrides`; across two legal orders
the framework gives that clause no settling force, and so the canton's rule stays a finding). -/
def federacija : Norm Slucaj Odluka :=
  { source := izvorZP, enacted := 20140814, scope := fun _ => True
    overrides := fun src => src.rank = .law
    deontic := .permission fun s c => c = .neIzreci ∨ smijeZabraniti s }

/-- An arms dealer, a company, that for the second time sells a weapon without observing čl. 64 (tač. bb). -/
def trgovac : Slucaj :=
  { okrivljeni := .pravnoLice, tacka := "bb", ponovljen := true, vrseciDjelatnost := true, sudUtvrdioOpasnost := false }

/-- The same by a craftsman, where the court has found no danger of new misdemeanours. -/
def obrtnik : Slucaj := { trgovac with okrivljeni := .obrtnik }

theorem nerijeseno {a b : Norm Slucaj Odluka} (ha : a.source.jurisdiction = .canton "Sarajevo")
    (hb : b.source.jurisdiction = .fbih) (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; simp) hya hyb

/-- **The conflict.** For the company's repeated misdemeanour the cantonal law obliges the court to impose the ban; čl. 32
st. 4 allows the court not to. -/
theorem conflict : GenuineConflict federacija kanton :=
  ⟨trgovac, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (by simp [kanton, trgovac, tackeStava4]),
      .neIzreci, Or.inl rfl, by simp⟩,
    (nerijeseno (a := kanton) (b := federacija) rfl rfl (fun h => h) (fun h => h)).symm⟩

/-- Čl. 32 st. 3 as a limit: no ban on a natural person without its two conditions. -/
def granica : Norm Slucaj Odluka :=
  { source := { izvorZP with article := "čl. 32 st. 3" }, enacted := 20140814
    scope := fun s => s.okrivljeni = .obrtnik
    overrides := fun src => src.rank = .law
    deontic := .duty fun s c => c = .izreciZabranu → smijeZabraniti s }

/-- For the craftsman the clash is sharper: the canton orders a ban the federal law does not let the court impose. This does
not depend on reading 'može' as leave not to impose. -/
theorem conflict_obrtnik : GenuineConflict kanton granica :=
  ⟨obrtnik, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, obrtnik, trgovac, tackeStava4]),
      Norm.applies_of_no_exceptions rfl rfl,
      fun c ⟨h1, h2⟩ => by
        have h := h2 h1
        simp [smijeZabraniti, obrtnik, trgovac] at h⟩,
    nerijeseno rfl rfl (fun h => h) (fun h => h)⟩

/-- 'Sud može' read as a bare power, which another law may turn into a duty. -/
def samoOvlast : Norm Slucaj Odluka :=
  { federacija with deontic := .permission fun s c => c = .izreciZabranu ∧ smijeZabraniti s }

/-- Control: on that reading nothing collides (for a company; the craftsman's case above remains). -/
theorem bez_sukoba_ako_je_samo_ovlast : ¬ GenuineConflict samoOvlast kanton := by
  intro ⟨_, ⟨_, _, _, h, hn⟩, _⟩
  exact hn h.1

end BihLaw.Findings.Bih2917CrossCheck
