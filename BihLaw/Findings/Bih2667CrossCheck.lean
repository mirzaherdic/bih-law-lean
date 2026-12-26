import BihLaw.Defeasible

/-!
# BIH-2667, cross-check (MH-2309)

Independent second formalization. A member of the independent board for selection and review (police commissioner, Kanton 10) is
convicted of a criminal offence and only fined. The cantonal law orders the assembly to dismiss the member, because the
condition of having no conviction is no longer met. Čl. 117 st. 2 of the FBiH Criminal Code (KZ) says that no legal
consequence of a conviction can arise when a fine was imposed, and čl. 118 st. 1 tač. a lists the end of a function
among those consequences.
-/

namespace BihLaw.Findings.Bih2667CrossCheck

/-- What the criminal court imposed (the main or only sanction). The last four are those of KZ čl. 117 st. 2. -/
inductive Sanction where
  | zatvor
  | novcanaKazna
  | sudskaOpomena
  | uvjetnaOsuda
  | oslobodjenKazne
  deriving Repr, DecidableEq

/-- A member of the board and a judgment that finds the member guilty of a criminal offence. -/
structure Situation where
  /-- The person is a member of the board. -/
  clan : Bool
  /-- The mandate still runs ('prije isteka mandata'). -/
  mandatTraje : Bool
  /-- At the appointment the member met the condition, so that it can later cease to be met ('prestane ispunjavati'). -/
  ispunjavaoPriImenovanju : Bool
  /-- A court has since found the member guilty of a criminal offence. -/
  osudjen : Bool
  /-- The judgment is final (KZ čl. 119 st. 1: consequences start 'danom pravosnažnosti presude'). -/
  pravosnazna : Bool
  /-- The conviction has been deleted; the person then counts as not convicted (KZ čl. 125 st. 7). -/
  osudaBrisana : Bool
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1), not by state, RS, Brčko or foreign law. -/
  djeloPoZakonuUFederaciji : Bool
  sanction : Sanction
  /-- čl. 33 st. 1 "na prijedlog Povjerenstva", st. 5 "Ukoliko utvrdi postojanje razloga za razrješenje … odmah pokreće
  postupak razrješenja": the committee has found the ground and proposed the dismissal. -/
  razlogUtvrdjen : Bool

/-- The consequences of KZ čl. 118 other than the end of a function, which is `Conduct.smjena`. -/
inductive DrugaPosljedica where
  | prestanakZaposlenjaIliZvanja
  | oduzimanjeDozvolaIliStatusa
  | lisenjeOdlikovanja
  | zabranaPoslovaIliFunkcija
  | zabranaZvanjaIliUnapredjenja
  | zabranaSticanjaDozvola
  deriving Repr, DecidableEq

/-- What is attached to the conviction by those who apply the law, first of all the assembly. -/
structure Conduct where
  /-- The member's function ends by dismissal because of the conviction. -/
  smjena : Bool
  /-- Any other consequence of KZ čl. 118. -/
  druga : DrugaPosljedica → Bool

/-- Whether dismissal for lost eligibility after a conviction is a 'pravna posljedica osude'. -/
inductive Reading where
  /-- It is: KZ čl. 118 st. 1 tač. a names the effect ('prestanak vršenja određenih … funkcija u organima vlasti'), not
  the technique by which a law brings it about. The reading of the claim. -/
  | posljedica
  /-- It is not: a condition for membership is something else than a consequence. The reading not taken. -/
  | samoUvjet
  deriving Repr, DecidableEq

/-- Zakon o unutarnjim poslovima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26), čl. 33 st. 1: "Skupština će na prijedlog Povjerenstva za izbor i imenovanje razriješiti člana Neovisnog odbora za izbor
i reviziju prije isteka mandata u slučajevima ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je
imenovan za člana Neovisnog odbora za izbor i reviziju"; čl. 29: "Član Neovisnog odbora za izbor i reviziju može biti
svaka osoba koja: … g) nije osuđivana za kazneno djelo".

Conditions: membership during the mandate, the condition met at the appointment and lost since by a final conviction that has not been
deleted, and the ground found by the committee. Neither article distinguishes by sanction or by the law that
lays the offence down, and neither has an exception. -/
def smjena : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "10"
    rank := .law
    act := "Zakon o unutarnjim poslovima Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26"
    article := "čl. 33 st. 1 tač. a, čl. 29 tač. g" }
  scope s := s.clan = true ∧ s.mandatTraje = true ∧ s.ispunjavaoPriImenovanju = true ∧ s.osudjen = true ∧ s.pravosnazna = true ∧
    s.osudaBrisana = false ∧ s.razlogUtvrdjen = true
  deontic := .duty fun _ c => c.smjena = true

/-- KZ FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne." Čl. 118 st. 1: "Pravne posljedice
osude koje se odnose na prestanak ili gubitak određenih prava jesu: a) prestanak vršenja određenih poslova ili funkcija
u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama". Čl. 14 st. 1: "Odredbe Općeg dijela ovog zakona
primjenjuju se prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji." Čl. 117 st. 3 lets only a law
lay consequences down; it makes no exception from st. 2 for such a law. -/
def bezPosljedica (r : Reading) : Norm Situation Conduct where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 117 st. 2, čl. 118 st. 1 tač. a" }
  scope s := s.osudjen = true ∧ s.pravosnazna = true ∧ s.djeloPoZakonuUFederaciji = true ∧
    (s.sanction = .novcanaKazna ∨ s.sanction = .sudskaOpomena ∨ s.sanction = .uvjetnaOsuda ∨
      s.sanction = .oslobodjenKazne)
  deontic := .duty fun _ c => (∀ p, c.druga p = false) ∧ (r = .posljedica → c.smjena = false)

/-- A member appointed without a conviction, finally convicted during the mandate of an offence under the FBiH
Criminal Code, with the given sanction. -/
def member (x : Sanction) : Situation where
  clan := true
  mandatTraje := true
  ispunjavaoPriImenovanju := true
  osudjen := true
  pravosnazna := true
  osudaBrisana := false
  djeloPoZakonuUFederaciji := true
  sanction := x
  razlogUtvrdjen := true

/-- The collision for each of the four sanctions of čl. 117 st. 2. -/
theorem collide (x : Sanction) (hx : x ≠ .zatvor) :
    Collide smjena (bezPosljedica .posljedica) (member x) := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [smjena, member]),
    Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · cases x <;> simp_all [bezPosljedica, member]
  · intro c ⟨h1, _, h2⟩
    have h1' : c.smjena = true := h1
    rw [h2 rfl] at h1'
    cases h1'

/-- Two legal orders, and neither text gives way to the other. -/
theorem unsettled (r : Reading) :
    ¬ Settled smjena (bezPosljedica r) ∧ ¬ Settled (bezPosljedica r) smjena :=
  unsettled_of_order_ne (by simp [smjena, bezPosljedica]) (fun h => h) (fun h => h)

/-- Witness: a member of the board, appointed without a conviction, is fined by a final judgment for an offence under the
FBiH Criminal Code; the conviction has not been deleted and the committee has found the ground. The member no longer
meets the condition of having no conviction, so the assembly must dismiss; the sanction is a fine, so the function may
not end because of the conviction. -/
theorem conflict : GenuineConflict smjena (bezPosljedica .posljedica) :=
  ⟨member .novcanaKazna, collide _ (by decide), unsettled _⟩

/-- Control: after a prison sentence čl. 117 st. 2 does not apply and nothing collides. -/
theorem no_collision_after_prison (r : Reading) : ¬ Collide smjena (bezPosljedica r) (member .zatvor) := by
  intro ⟨_, h, _⟩
  have := h.1
  simp [bezPosljedica, member] at this

/-- Control: if a dismissal for lost eligibility were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_only_condition : ¬ GenuineConflict smjena (bezPosljedica .samoUvjet) := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, fun _ => false⟩ ⟨rfl, fun _ => rfl, fun h => by cases h⟩

end BihLaw.Findings.Bih2667CrossCheck
