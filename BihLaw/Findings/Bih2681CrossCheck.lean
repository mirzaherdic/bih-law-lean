import BihLaw.Defeasible

/-!
# BIH-2681, cross-check: suspension of a civil servant when criminal proceedings start (Tuzlanski kanton)

Second formalization, written from the corpus texts without the first (MH-2339).
The cantonal civil service law orders the head of the authority to suspend a civil servant at once when criminal
proceedings are started for an offence committed in performing official duty. Čl. 19 of the FBiH criminal procedure law
postpones every restriction of rights attached to the start of criminal proceedings: to the confirmation of the
indictment, and for offences punishable by up to five years (or by a fine) to the convicting judgment.
-/

namespace BihLaw.Findings.Bih2681CrossCheck

/-- A civil servant and the criminal case against them, at the moment the head of the authority decides. -/
structure Predmet where
  /-- A civil servant appointed to a post in an 'organ državne službe' the cantonal law covers. -/
  drzavniSluzbenik : Bool
  /-- A special law regulates the status of these particular civil servants otherwise (čl. 1). -/
  posebanZakonZaSluzbenika : Bool
  /-- 'pokrene krivični postupak': criminal proceedings are open against them. -/
  postupakPokrenut : Bool
  /-- The court proceeds under the FBiH criminal procedure law (its čl. 1: municipal and cantonal courts and the
  Supreme Court of the Federation), not under the law of the Court of BiH. -/
  poZkpFBiH : Bool
  /-- The offence was 'počinjeno u obavljanju službene dužnosti'. -/
  uObavljanjuDuznosti : Bool
  /-- The highest prison sentence laid down for the offence, in months (0: none). -/
  najvisaKaznaMjeseci : Nat
  /-- A fine is laid down as the principal penalty. -/
  novcanaKaoGlavna : Bool
  /-- 'potvrđivanje optužnice' has taken place. -/
  optuznicaPotvrdjena : Bool
  /-- 'donesena osuđujuća presuda', final or not. -/
  osudjujucaPresuda : Bool
  /-- They are in detention ('u pritvoru'). -/
  pritvor : Bool
  /-- The court has imposed a prohibition measure (ZKP čl. 140 and 140a, as a ban on official duties). -/
  mjeraZabrane : Bool

/-- The head's decision: `true` when the civil servant is suspended now because criminal proceedings were started.
Suspension on another ground (disciplinary proceedings, detention) is not this conduct. -/
abbrev Suspendovan := Bool

def zakonKanton : Source where
  jurisdiction := .canton "Tuzlanski"
  rank := .law
  act := "Закон о државној служби у Тузланском кантону"
  gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
  article := "čl. 65 st. 1"

def zkp : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 19"

/-- Čl. 65 st. 1: "Руководилац органа државне службе дужан је државног службеника одмах суспендовати ако се: а) против
државног службеника покрене кривични поступак за кривично дјело почињено у обављању службене дужности или/и б) државни
службеник налази у притвору." St. 4: the suspension lasts 'до окончања истраге односно кривичног поступка'.

Encoded: a civil servant (čl. 2 st. 2) of an authority of the canton, city or municipality (čl. 2 st. 1), criminal
proceedings started, for an offence in performing official duty (item а). Detention (item б) is another ground, and
st. 2 a power for other cases. Exception, čl. 1: 'ако за одређене државне службенике посебним законом није другачије
одређено'. It means laws on the status of particular civil servants; the criminal procedure law speaks of every
accused, so the clause is no `yields` to it. -/
def suspenzija : Norm Predmet Suspendovan where
  source := zakonKanton
  scope := fun p => p.drzavniSluzbenik = true ∧ p.postupakPokrenut = true ∧ p.uObavljanjuDuznosti = true
  exceptions := [{ source := { zakonKanton with article := "čl. 1" },
                   holds := fun p => p.posebanZakonZaSluzbenika = true }]
  deontic := .duty fun _ c => c = true

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom'. -/
def LakseDjelo (p : Predmet) : Prop := p.najvisaKaznaMjeseci ≤ 60 ∨ p.novcanaKaoGlavna = true

/-- The moment from which čl. 19 lets the consequences begin: for the lighter offences the convicting judgment, for
the others the confirmation of the indictment. -/
def Nastupile (p : Predmet) : Prop :=
  (LakseDjelo p → p.osudjujucaPresuda = true) ∧ (¬ LakseDjelo p → p.optuznicaPotvrdjena = true)

/-- ZKP čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove
posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim
djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."

Conditions: proceedings under this law (čl. 1) are open, and the prescribed consequence is a 'ograničenje određenih
prava'. That suspension is one is a reading of the law, not a fact of the case, so it is the parameter
`ogranicava`. 'ako ovim zakonom nije drugačije određeno' is an exception: detention and the court's prohibition
measures (čl. 140, 140a: 'zabranu preduzimanja određenih … službenih dužnosti'), which this law itself allows earlier.
The words name 'ovim zakonom' only, so the norm yields to no cantonal law. -/
def posljedice (ogranicava : Prop) : Norm Predmet Suspendovan where
  source := zkp
  scope := fun p => p.poZkpFBiH = true ∧ p.postupakPokrenut = true ∧ ogranicava
  exceptions := [{ source := zkp, holds := fun p => p.pritvor = true ∨ p.mjeraZabrane = true }]
  deontic := .duty fun p c => c = true → Nastupile p

/-- A civil servant of a cantonal ministry, at liberty and under no court measure, is tried before a municipal court
for negligent work in office committed in performing official duty (KZ FBiH čl. 387 st. 1: three months to five
years). The indictment is confirmed, so the proceedings are open on any reading of 'pokrene'; no judgment is given. -/
def svjedok : Predmet where
  drzavniSluzbenik := true
  posebanZakonZaSluzbenika := false
  postupakPokrenut := true
  poZkpFBiH := true
  uObavljanjuDuznosti := true
  najvisaKaznaMjeseci := 60
  novcanaKaoGlavna := false
  optuznicaPotvrdjena := true
  osudjujucaPresuda := false
  pritvor := false
  mjeraZabrane := false

/-- **Conflict.** In `svjedok` the cantonal law requires suspension at once, because proceedings are open for an
offence in office; čl. 19 lets that consequence begin only with a convicting judgment, because the offence carries up
to five years. Suspension *is* read as a 'ograničenje određenih prava': it takes the civil
servant from the post (čl. 64 st. 2 а speaks of the return to it) and halves the pay (čl. 67 st. 1).
The two laws belong to different legal orders and neither yields to the other, so nothing settles the collision. -/
theorem conflict : GenuineConflict suspenzija (posljedice True) := by
  refine ⟨svjedok, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [suspenzija, posljedice, zakonKanton, zkp])
    (by simp [suspenzija]) (by simp [posljedice])⟩
  · simp [Norm.applies, suspenzija, svjedok]
  · simp [Norm.applies, posljedice, svjedok]
  · intro c ⟨h, g⟩
    have := (g h).1 (Or.inl (by decide))
    exact absurd this (by decide)

/-- Control: if suspension were no restriction of rights, čl. 19 would not reach it and nothing would collide. -/
theorem no_conflict_if_no_restriction : ¬ GenuineConflict suspenzija (posljedice False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.2.2

/-- Control: once the consequences may begin (a convicting judgment for the lighter offences, a confirmed indictment
for the others), nothing collides. -/
theorem no_collision_once_begun (p : Predmet) (h : Nastupile p) : ¬ Collide suspenzija (posljedice True) p :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => h⟩

/-- Control: with detention or a court measure the exception removes čl. 19. -/
theorem no_collision_with_court_measure (p : Predmet) (h : p.pritvor = true ∨ p.mjeraZabrane = true) :
    ¬ Collide suspenzija (posljedice True) p :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2681CrossCheck
