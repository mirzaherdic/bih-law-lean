import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1421, cross-check (MH-1347)

Second formalization, written without reading `BihLaw.Findings.Bih1421` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1347 and the texts in `corpus/`.

**The texts.**

* USK Zakon o državnoj službi čl. 4 st. 1: "Struktura državnih službenika i namještenika u organima državne službe okvirno
  odražava nacionalnu strukturu stanovništva prema posljednjem popisu stanovništva." St. 2: the Government or the other
  competent authority supervises this and takes measures "da se ostvari poštivanje principa proporcionalne zastupljenosti".
* Čl. 1: the law covers the cantonal administration; čl. 93: also civil servants and employees of city and municipal
  bodies and of the services of courts, "ako posebnim zakonom nije drugačije propisano"; čl. 10: persons left out.
* Ustav FBiH čl. IX.11a: "Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim institucijama
  u Federaciji BiH. Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz 1991. godine, dok
  se Aneks 7. u potpunosti ne provede, …"; its public institutions are "ministarstva u Vladi Federacije BiH i vladama
  kantona, općinski organi vlasti, kantonalni i općinski sudovi".
* Čl. V.1 tač. c: each canton ensures it in its ministries, "u skladu … sa popisom stanovništva iz 1991. godine do potpune
  provedbe Aneksa 7."; čl. VI.1 tač. c: the same for municipal bodies.
* Čl. IX.7 st. 1: the 1991 results "će se koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se
  Aneks 7. u potpunosti ne provede"; st. 2 (Amandman CXXVIII, 79/22): "Izuzetno", the last census for the election of
  delegates to the Dom naroda only.

**Readings.**

* What the two rules fix is the census the national structure is taken from. 'Okvirno' says how closely the staff follows
  that structure, not which census gives it, so `conflict` needs no reading of it. What the word does to the staff itself
  is `sastav_conflict`: wherever the two censuses differ by more than the margins allowed, no staff meets both.
* "u skladu sa Zakonom o državnoj službi Bosne i Hercegovine" (IX.11a) does not bring in that law's own 'posljednji popis'
  (its čl. 2 st. 2): the sentence itself names 1991 and its end date, and V.1, VI.1 and IX.7 repeat them without that
  reference. "Entitetski zakoni" that specify the principle are not cantonal laws, and specify, not replace, the census.
* City bodies are not among the institutions IX.11a lists ('općinski organi vlasti'), so they are kept apart here.
* The Constitution is no 'poseban zakon' of čl. 93, so that clause does not make the cantonal rule yield to it.
* That Annex 7 is not fully implemented is a determination no article gives a criterion for (`aneks7UToku`); the preamble of
  the decision in 79/22 says it "nije proglašen provedenim".

**After the comparison** (MH-1347): the blind version had Annex 7 as a `Bool` of the situation, which hid the determination.
It is now the open term the first module also has, and the theorems take it as a hypothesis. Nothing else was changed.
`sastav_conflict` is the theorem that answers the first module's `conflict` (the conduct is the staff's composition).
-/

namespace BihLaw.Findings.Bih1421CrossCheck

open BihLaw

/-- The body whose staff is looked at. -/
inductive Organ where
  | kantonalnoMinistarstvo
  /-- administrations and administrative organizations of the canton that are no ministry -/
  | drugaKantonalnaUprava
  | opcinskiOrgan
  | gradskiOrgan
  | sluzbaSuda
  deriving Repr, DecidableEq

/-- What demographic data are needed for. -/
inductive Svrha where
  | sastavOsoblja
  | izborDelegataDomaNaroda
  deriving Repr, DecidableEq

structure Situation where
  organ : Organ
  svrha : Svrha
  /-- the staff in question are civil servants or employees and none of the persons of čl. 10 -/
  sluzbeniciINamjestenici : Bool
  /-- for the bodies of čl. 93: a special law provides otherwise -/
  posebanZakonDrugacije : Bool
  /-- the year of the last census -/
  posljednjiPopis : Nat
  deriving Repr, DecidableEq

/-- Čl. 1 and 93: the cantonal administration always; the other bodies unless a special law provides otherwise. -/
def uOrganuDrzavneSluzbe (s : Situation) : Prop :=
  s.organ = .kantonalnoMinistarstvo ∨ s.organ = .drugaKantonalnaUprava ∨ s.posebanZakonDrugacije = false

/-- Conditions of čl. 4 st. 1 with čl. 1, 10 and 93. -/
def kantonalniUvjeti (s : Situation) : Prop :=
  s.svrha = .sastavOsoblja ∧ s.sluzbeniciINamjestenici = true ∧ uOrganuDrzavneSluzbe s

def kantonalniIzvor : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article := "čl. 4 st. 1" }

def ustavniIzvor (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := clan }

/-- 'dok se Aneks 7. u potpunosti ne provede': Annex 7 is not yet fully implemented. -/
def aneks7UToku : OpenTerm Situation where
  term := "do potpune provedbe Aneksa 7."
  source := ustavniIzvor "čl. V.1 tač. c"
  decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
  why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented"

/-- Čl. IX.7 st. 2: the last census for the election of delegates to the Dom naroda. -/
def domNaroda : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .constitution
      act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 79/22, 80/22", article := "Amandman CXXVIII" }
  holds s := s.svrha = .izborDelegataDomaNaroda

/-! ## The census that gives the national structure

The conduct is the year of the census by which the staff's composition is set and supervised. -/

/-- Čl. 4 st. 1: 'prema posljednjem popisu stanovništva'. -/
def kantonalni : Norm Situation Nat where
  source := kantonalniIzvor
  enacted := 20170816
  scope := kantonalniUvjeti
  deontic := .duty fun s popis => popis = s.posljednjiPopis

/-- A constitutional provision that takes 1991 for the bodies `organi` until Annex 7 is fully implemented. -/
def ustavni (clan : String) (organi : Situation → Prop) : Norm Situation Nat where
  source := ustavniIzvor clan
  scope s := organi s ∧ aneks7UToku.Holds s
  exceptions := [domNaroda]
  deontic := .duty fun _ popis => popis = 1991

/-- Čl. IX.11a: cantonal ministries, municipal bodies, courts. -/
def ix11a : Norm Situation Nat :=
  ustavni "čl. IX.11a" fun s =>
    s.organ = .kantonalnoMinistarstvo ∨ s.organ = .opcinskiOrgan ∨ s.organ = .sluzbaSuda

/-- Čl. V.1 tač. c: cantonal ministries. -/
def v1c : Norm Situation Nat := ustavni "čl. V.1 tač. c" fun s => s.organ = .kantonalnoMinistarstvo

/-- Čl. VI.1 tač. c: municipal bodies. -/
def vi1c : Norm Situation Nat := ustavni "čl. VI.1 tač. c" fun s => s.organ = .opcinskiOrgan

/-- Čl. IX.7 st. 1: every calculation that needs demographic data. -/
def ix7 : Norm Situation Nat := ustavni "čl. IX.7" fun _ => True

/-- Staff of a body, the last census one of 2013. -/
def witness (o : Organ) : Situation := ⟨o, .sastavOsoblja, true, false, 2013⟩

theorem ustavni_conflict (clan : String) (organi : Situation → Prop) (o : Organ) (h : organi (witness o))
    (h7 : Determined [aneks7UToku] (witness o)) :
    GenuineConflict kantonalni (ustavni clan organi) := by
  refine ⟨witness o, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [kantonalni, kantonalniIzvor, ustavni, ustavniIzvor])
    id id⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr rfl)⟩
  · refine ⟨⟨h, h7 _ (List.Mem.head _)⟩, ?_⟩
    intro e he
    simp only [ustavni, List.mem_singleton] at he
    subst he
    exact fun hc => nomatch hc
  · intro popis ⟨h1, h2⟩
    have h1' : popis = 2013 := h1
    have h2' : popis = 1991 := h2
    omega

/-- **Witness**: the civil servants and employees of a ministry of the canton, the last census being one of 2013 with Annex
7 not fully implemented. Čl. 4 st. 1 takes the national structure from the last census, čl. IX.11a from that of 1991. -/
theorem conflict (h7 : Determined [aneks7UToku] (witness .kantonalnoMinistarstvo)) :
    GenuineConflict kantonalni ix11a :=
  ustavni_conflict _ _ .kantonalnoMinistarstvo (Or.inl rfl) h7

/-- The same for a municipal body. -/
theorem conflict_opcina (h7 : Determined [aneks7UToku] (witness .opcinskiOrgan)) :
    GenuineConflict kantonalni ix11a :=
  ustavni_conflict _ _ .opcinskiOrgan (Or.inr (Or.inl rfl)) h7

theorem conflict_v1c (h7 : Determined [aneks7UToku] (witness .kantonalnoMinistarstvo)) :
    GenuineConflict kantonalni v1c :=
  ustavni_conflict _ _ .kantonalnoMinistarstvo rfl h7

theorem conflict_vi1c (h7 : Determined [aneks7UToku] (witness .opcinskiOrgan)) :
    GenuineConflict kantonalni vi1c :=
  ustavni_conflict _ _ .opcinskiOrgan rfl h7

theorem conflict_ix7 (h7 : Determined [aneks7UToku] (witness .kantonalnoMinistarstvo)) :
    GenuineConflict kantonalni ix7 :=
  ustavni_conflict _ _ .kantonalnoMinistarstvo trivial h7

/-- Control: once Annex 7 is fully implemented, nothing collides. -/
theorem nema_sukoba_nakon_aneksa7 (s : Situation) (h : ¬ aneks7UToku.Holds s) : ¬ Collide kantonalni ix11a s := by
  intro ⟨_, hb, _⟩
  exact h hb.1.2

/-- Control: while the census of 1991 was the last one, nothing collided. -/
theorem nema_sukoba_dok_je_posljednji_1991 (s : Situation) (h : s.posljednjiPopis = 1991) :
    ¬ Collide kantonalni ix11a s := by
  intro ⟨_, _, hc⟩
  exact hc 1991 ⟨Eq.symm h, rfl⟩

/-! ## The staff itself

The conduct is the staff's composition. 'Okvirno' leaves a margin `w`, and 'proporcionalno' at least the rounding to whole
posts, `v`; no article gives either, so the theorem holds for all of them below the distance of the two censuses. -/

/-- Shares of the constituent peoples and the Others, in thousandths. -/
structure Udjeli where
  bosnjaci : Nat
  hrvati : Nat
  srbi : Nat
  ostali : Nat
  deriving Repr, DecidableEq

/-- `a` and `b` differ by at most `m`. -/
def Blizu (m a b : Nat) : Prop := a ≤ b + m ∧ b ≤ a + m

/-- The composition follows the structure `p` within `m` in every group. -/
def Odrazava (m : Nat) (sastav p : Udjeli) : Prop :=
  Blizu m sastav.bosnjaci p.bosnjaci ∧ Blizu m sastav.hrvati p.hrvati ∧
    Blizu m sastav.srbi p.srbi ∧ Blizu m sastav.ostali p.ostali

structure SituacijaPopisa where
  opca : Situation
  popis1991 : Udjeli
  posljednji : Udjeli

def kantonalniSastav (w : Nat) : Norm SituacijaPopisa Udjeli where
  source := kantonalniIzvor
  enacted := 20170816
  scope s := kantonalniUvjeti s.opca
  deontic := .duty fun s sastav => Odrazava w sastav s.posljednji

def ustavniSastav (v : Nat) : Norm SituacijaPopisa Udjeli where
  source := ustavniIzvor "čl. IX.11a"
  scope s := ix11a.applies s.opca
  deontic := .duty fun s sastav => Odrazava v sastav s.popis1991

/-- For a ministry, where the share of one people differs between the two censuses by more than both margins together, no
staff meets both rules. -/
theorem sastav_conflict (w v : Nat) (p q : Udjeli) (h : q.srbi + w + v < p.srbi)
    (h7 : Determined [aneks7UToku] (witness .kantonalnoMinistarstvo)) :
    GenuineConflict (kantonalniSastav w) (ustavniSastav v) := by
  refine ⟨⟨witness .kantonalnoMinistarstvo, p, q⟩, ⟨?_, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [kantonalniSastav, kantonalniIzvor, ustavniSastav, ustavniIzvor]) id id⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩
  · refine Norm.applies_of_no_exceptions rfl ⟨⟨Or.inl rfl, h7 _ (List.Mem.head _)⟩, ?_⟩
    intro e he
    simp only [ix11a, ustavni, List.mem_singleton] at he
    subst he
    exact fun hc => nomatch hc
  · intro c ⟨⟨_, _, h1, _⟩, ⟨_, _, h2, _⟩⟩
    have h1' : c.srbi ≤ q.srbi + w := h1.1
    have h2' : p.srbi ≤ c.srbi + v := h2.2
    omega

/-- Control: where both censuses give the same structure, one staff meets both rules. -/
theorem sastav_bez_sukoba (w v : Nat) (s : SituacijaPopisa) (h : s.posljednji = s.popis1991) :
    ¬ Collide (kantonalniSastav w) (ustavniSastav v) s := by
  intro ⟨_, _, hc⟩
  have refl : ∀ m a, Blizu m a a := fun m a => ⟨Nat.le_add_right a m, Nat.le_add_right a m⟩
  refine hc s.posljednji ⟨⟨refl _ _, refl _ _, refl _ _, refl _ _⟩, ?_⟩
  show Odrazava v s.posljednji s.popis1991
  rw [h]
  exact ⟨refl _ _, refl _ _, refl _ _, refl _ _⟩

end BihLaw.Findings.Bih1421CrossCheck
