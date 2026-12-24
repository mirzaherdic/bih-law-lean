import BihLaw.Defeasible

/-!
# BIH-1270, cross-check (MH-1272)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona
(Službene novine Tuzlanskog kantona 16/22, 8/26), čl. 1–14, 19, 30–38; Zakon o plaćama i naknadama policijskih službenika
Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10), čl. 1–41.

**Claim.** The cantonal law never lets the basic salary fall below 70% of the average net salary; the federal law never
lets it pass 90% of the pay for the same post at the federal level. When that federal pay is below 7/9 of the average,
the floor stands above the ceiling.

## Readings

* *'Plaće za takva radna mjesta na federalnom nivou'* (čl. 33 st. 1) compares the cantonal **basic** salary with the
  federal 'plaća'. The words allow the basic salary (like with like) or the salary of čl. 7 st. 2, which adds the special
  supplement and pay for overtime, night and holiday work. The ceiling is written for both (`Osnova`); the conflict is
  proved on each.
* *The federal pay is itself at least 70% of the average* (čl. 6 st. 3). So the clash is confined to a band: from 70% to
  under 7/9 (77.78%) of the average. The witness respects that floor.
* *Čl. 31 st. 1* asks the cantonal rules to agree with čl. 6, so with the same 70% floor. This does not lift the ceiling:
  čl. 33 st. 1 has no exception for a salary raised to the floor, and 'ne može prijeći' is unconditional.
* *Union consent* (čl. 33 st. 1) is how the canton prescribes the coefficients, not a condition of the ceiling.
* *Full time.* Both laws state the basic salary for full-time work (cantonal čl. 8 st. 2, federal čl. 6 st. 2). Half-time
  work under cantonal čl. 8 st. 5 is an exception to the floor.
-/

namespace BihLaw.Findings.Bih1270CrossCheck

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 16/22, 8/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- How the post compares with posts at the federal level. -/
inductive Poredjenje where
  | isto
  | slicno
  | bezUporedivog
  deriving DecidableEq, Repr

/-- The month's basic salary of one police officer. Amounts are net, in fening. -/
structure Slucaj where
  /-- Police officer of the Uprava policije of the canton's Ministry of Interior (cantonal čl. 1, 2 tač. a; federal
  čl. 31 st. 1 'u kantonalnim ministarstvima unutrašnjih poslova'). -/
  sluzbenikMUPaTK : Bool
  /-- Half-time work under a right from employment (cantonal čl. 8 st. 5). -/
  polovinaRadnogVremena : Bool
  mjesto : Poredjenje
  /-- Average net salary paid in the Federation, last published figure. -/
  prosjek : Nat
  /-- Basic salary for the federal post (federal čl. 6). -/
  fedOsnovna : Nat
  /-- The other parts of the federal pay (federal čl. 7 st. 2: the supplement of čl. 10, pay under čl. 16). -/
  fedDodaci : Nat

/-- What 'plaća za takva radna mjesta na federalnom nivou' means. -/
inductive Osnova where
  | osnovnaPlaca
  | placaSaDodacima
  deriving DecidableEq, Repr

def Slucaj.fedPlaca (s : Slucaj) : Osnova → Nat
  | .osnovnaPlaca => s.fedOsnovna
  | .placaSaDodacima => s.fedOsnovna + s.fedDodaci

/-- Cantonal čl. 8 st. 3: "Osnovna plaća policijskog službenika ne može biti manja od 70% od prosječne neto plaće isplaćene
u Federaciji Bosne i Hercegovine … prema posljednjem objavljenom statističkom podatku." St. 4: where base times
coefficient gives less, "policijskom službeniku će se isplatiti plaća u iznosu iz stava (3) ovog člana". The conduct is the
basic salary set for the month. Exception, st. 5: work "sa polovinom radnog vremena" is paid under other rules. -/
def najmanje70 : Norm Slucaj Nat :=
  { source := tk "čl. 8 st. 3", enacted := 20220916,
    scope := fun s => s.sluzbenikMUPaTK = true,
    exceptions := [{ source := tk "čl. 8 st. 5", holds := fun s => s.polovinaRadnogVremena = true }],
    deontic := .duty fun s placa => 70 * s.prosjek ≤ 100 * placa }

/-- Federal čl. 33 st. 1: "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim
da osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom
nivou." -/
def najvise90 (o : Osnova) : Norm Slucaj Nat :=
  { source := fbih "čl. 33 st. 1", enacted := 20100730,
    scope := fun s => s.sluzbenikMUPaTK = true ∧ (s.mjesto = .isto ∨ s.mjesto = .slicno),
    deontic := .duty fun s placa => 100 * placa ≤ 90 * s.fedPlaca o }

/-- A full-time 'policajac' on a post that exists at the federal level too. The average net salary is 1,700 KM; the federal
basic salary is raised to the floor of čl. 6 st. 4, 1,190 KM; the supplement is 5% of it, 59.50 KM. -/
def witness : Slucaj :=
  { sluzbenikMUPaTK := true, polovinaRadnogVremena := false, mjesto := .isto, prosjek := 170000,
    fedOsnovna := 119000, fedDodaci := 5950 }

/-- The witness keeps to the federal law: its basic salary is not under 70% of the average (čl. 6 st. 3) and its supplement
not over 30% of the basic salary (čl. 10 st. 1). -/
theorem witness_po_federalnom_zakonu :
    70 * witness.prosjek ≤ 100 * witness.fedOsnovna ∧ 100 * witness.fedDodaci ≤ 30 * witness.fedOsnovna := by
  decide

theorem unsettled (o : Osnova) : ¬ Settled najmanje70 (najvise90 o) ∧ ¬ Settled (najvise90 o) najmanje70 :=
  unsettled_of_order_ne (by simp [najmanje70, najvise90, tk, fbih]) (fun h => h) (fun h => h)

/-- The conflict on either reading of the federal 'plaća'. -/
theorem conflict_oba_citanja (o : Osnova) : GenuineConflict najmanje70 (najvise90 o) := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ?_⟩, unsettled o⟩
  · simp [najmanje70, witness]
  · simp [najvise90]
  · intro c ⟨h₁, h₂⟩
    cases o <;> simp only [witness, Slucaj.fedPlaca] at h₁ h₂ <;> omega

/-- In `witness` the cantonal law asks for at least 1,190 KM. The federal law allows at most 1,124.55 KM (90% of the federal
pay with its supplement; 1,071 KM if basic salaries are compared). No basic salary meets both. -/
theorem conflict : GenuineConflict najmanje70 (najvise90 .placaSaDodacima) := conflict_oba_citanja _

/-- The whole band: wherever both limits govern and the federal pay is below 7/9 of the average, they collide. -/
theorem sukob_ispod_sedam_devetina (o : Osnova) (s : Slucaj) (ha : najmanje70.applies s) (hb : (najvise90 o).applies s)
    (h : 9 * s.fedPlaca o < 7 * s.prosjek) : GenuineConflictAt najmanje70 (najvise90 o) s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled o⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : 70 * s.prosjek ≤ 100 * c := h₁
  have h₂ : 100 * c ≤ 90 * s.fedPlaca o := h₂
  omega

/-- Control: at 7/9 of the average or more (up to the rounding to a whole fening) the floor itself meets both limits. -/
theorem bez_sukoba_od_sedam_devetina (o : Osnova) (s : Slucaj) (h : 7 * s.prosjek + 9 ≤ 9 * s.fedPlaca o) :
    ¬ Collide najmanje70 (najvise90 o) s := by
  intro ⟨_, _, hc⟩
  refine hc ((7 * s.prosjek + 9) / 10) ⟨?_, ?_⟩
  · show 70 * s.prosjek ≤ 100 * ((7 * s.prosjek + 9) / 10)
    omega
  · show 100 * ((7 * s.prosjek + 9) / 10) ≤ 90 * s.fedPlaca o
    omega

end BihLaw.Findings.Bih1270CrossCheck
