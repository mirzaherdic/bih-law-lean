import BihLaw.Defeasible

/-!
# BIH-4432: pay compensation of a father who takes the maternity leave by agreement, Kanton 10

* ZR: Kanton 10, Zakon o radu (Narodne novine Hercegbosanske županije 10/22), čl. 62 st. 4: 'Nakon 42 dana poslije porođaja pravo na porodiljni dopust može koristiti i radnik - otac djeteta,
  ako se roditelji tako sporazumiju.' St. 5: also 'u slučaju smrti majke, ako majka napusti dijete ili ako iz drugih opravdanih razloga ne može koristiti porodiljni dopust'. Čl. 68 st. 1:
  'Za vrijeme korištenja porodiljnog dopusta radnik ima pravo na naknadu plaće, sukladno posebnom zakonu.'
* OD: Kanton 10, Odluka o pravu na naknadu umjesto plaće ženi-majci … (1/13, 6/15, 10/26), točka II st. 3: 'Pravo na naknadu umjesto plaće može ostvariti otac, odnosno usvojitelj djeteta u
  slučaju smrti majke, ako majka napusti dijete ili ako je majka iz opravdanih razloga spriječena koristiti to pravo.'

**Readings taken.** No words decide any of them.

* 'Sukladno posebnom zakonu' (ZR čl. 68 st. 1) leaves amount, payer and procedure to other rules, not whether a worker on the leave has the compensation; and OD is a decision of the
  canton's Assembly, no law. FBiH Zakon o zdravstvenom osiguranju čl. 125 st. 4 leaves that Assembly 'visina' and 'način' of the payment only. Other reading: `settled_if_decision_counts`. ZR čl. 176
  st. 2 ('Do donošenja propisa iz stavka 1. ovoga članka, primjenjivat će se propisi koji su se primjenjivali') would lead to the same result if it covered OD; it speaks of rules for carrying out ZR.
* The three cases of OD are a closed list: točka VI st. 4 asks a father for the proof of one of them, and has no proof for an agreement (`no_collision_if_list_open`).
* The compensation is the one the institute pays from the canton's budget (OD točka V; FBiH law čl. 125 st. 4); ZR čl. 68 st. 2 speaks only of a difference (`no_collision_if_other_payer`).
* A mother who agrees to go back to work is not 'spriječena' (`no_collision_if_agreement_prevents`).

**Priority.** One legal order, a law and a bylaw: the law is the higher one (`law_higher`), which does not settle the pair.
-/

namespace BihLaw.Findings.Bih4432

open BihLaw

/-- A father with residence in the canton, and the maternity leave after the birth of his child. -/
structure Father where
  isWorker : Bool
  /-- uses the maternity leave -/
  onLeave : Bool
  /-- days since the birth -/
  daysSinceBirth : Nat
  parentsAgreed : Bool
  motherDead : Bool
  motherLeft : Bool
  /-- the mother cannot use the leave -/
  motherPrevented : Bool
  /-- the reason that prevents her is justified -/
  reasonJustified : Bool
  /-- he is a director (ZR čl. 27 st. 4) -/
  director : Bool
  /-- his pay is regulated by one of the canton's laws on pay in the public service -/
  cantonalPayLaw : Bool

/-- Who pays compensation for the time of the leave. -/
structure Payment where
  byInstitute : Bool
  byOther : Bool

def labourLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu", gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def decision (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Odluka o pravu na naknadu umjesto plaće ženi-majci, za vrijeme odsutnosti s posla radi trudnoće, porođaja i njege djeteta"
    gazette := "Narodne novine Hercegbosanske županije 1/13, 6/15, 10/26", article }

def payLaw : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24", article := "čl. 32" }

/-- The three cases of ZR čl. 62 st. 5 and OD točka II st. 3. -/
def ThreeCases (f : Father) : Prop := f.motherDead = true ∨ f.motherLeft = true ∨ (f.motherPrevented = true ∧ f.reasonJustified = true)

/-- ZR čl. 62 st. 4, 5: when the father may use the leave. -/
def LeaveRight (f : Father) : Prop := (42 < f.daysSinceBirth ∧ f.parentsAgreed = true) ∨ ThreeCases f

/-- ZR čl. 68 st. 1 with čl. 62 st. 4, 5 (quoted above): a worker who uses the leave has the compensation, here from the institute. Exceptions: čl. 27 st. 4 ('Na ravnatelja se ne primjenjuju
odredbe Glave IV-VII. i XI. ovoga zakona'), and the canton's pay laws, which give their employees the compensation 'prema propisima kojima se uređuje ova oblast u Županiji' (čl. 32). -/
def compensation : Norm Father Payment :=
  { source := labourLaw "čl. 62 st. 4, čl. 68 st. 1"
    enacted := 20220921
    scope := fun f => f.isWorker = true ∧ LeaveRight f ∧ f.onLeave = true
    exceptions :=
      [ { source := labourLaw "čl. 27 st. 4", holds := fun f => f.director = true },
        { source := payLaw, holds := fun f => f.cantonalPayLaw = true } ]
    deontic := .duty fun _ p => p.byInstitute = true }

/-- OD točka II st. 3: the institute pays a father on the leave only in the cases `cases`. -/
def limitWith (cases : Father → Prop) : Norm Father Payment :=
  { source := decision "čl. II st. 3"
    enacted := 20130114
    scope := fun f => f.isWorker = true ∧ f.onLeave = true
    deontic := .duty fun f p => p.byInstitute = true → cases f }

def limit : Norm Father Payment := limitWith ThreeCases

theorem compensation_applies {f : Father} (h : compensation.scope f) (hd : f.director = false) (hp : f.cantonalPayLaw = false) : compensation.applies f := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [compensation, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he <;> simp_all

/-- A father from Livno, employed by a private company, who took the leave by agreement when the child was two months old. The mother is well and went back to work. -/
def father : Father :=
  { isWorker := true, onLeave := true, daysSinceBirth := 60, parentsAgreed := true, motherDead := false, motherLeft := false, motherPrevented := false
    reasonJustified := false, director := false, cantonalPayLaw := false }

/-- The labour law gives him the leave by agreement and the compensation for it; the decision gives a father the compensation only in three other cases. -/
theorem conflict : GenuineConflict compensation limit := by
  refine ⟨father, ⟨compensation_applies ⟨rfl, Or.inl ⟨by decide, rfl⟩, rfl⟩ rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro p ⟨h1, h2⟩
  rcases h2 h1 with h | h | h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h.1

/-- The law is the higher norm: it is the one to apply. That does not settle the pair. -/
theorem law_higher : PrevailsBy .superior compensation limit :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Other readings and controls -/

/-- If 'sukladno posebnom zakonu' (or ZR čl. 176 st. 2) let the decision say who has the compensation, the labour law would give way to it and the pair would be settled. -/
theorem settled_if_decision_counts :
    Settled limit { compensation with yields := fun src => src = limit.source } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- OD točka II st. 3 if its three cases were no closed list: it then asks nothing for a father it does not name. -/
def openList : Norm Father Payment :=
  { limit with deontic := .duty fun f p => ThreeCases f → p.byInstitute = true }

theorem no_collision_if_list_open (f : Father) : ¬ Collide compensation openList f :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, fun _ => rfl⟩

/-- If another payer (the employer) could owe the compensation, both acts could be kept. -/
theorem no_collision_if_other_payer (f : Father) :
    ¬ Collide { compensation with deontic := .duty fun _ p => p.byInstitute = true ∨ p.byOther = true } limit f :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h' => Bool.noConfusion h'⟩

/-- If the parents' agreement counted as a justified reason that prevents the mother, the decision would cover every father the labour law covers. -/
theorem no_collision_if_agreement_prevents (f : Father) :
    ¬ Collide compensation (limitWith fun f => ThreeCases f ∨ f.parentsAgreed = true) f :=
  fun ⟨ha, _, hc⟩ => hc ⟨true, false⟩ ⟨rfl, fun _ => ha.1.2.1.elim (fun h => Or.inr h.2) Or.inl⟩

/-- In the three cases nothing collides. -/
theorem no_collision_in_three_cases (f : Father) (h : ThreeCases f) : ¬ Collide compensation limit f :=
  fun hc => hc.2.2 ⟨true, false⟩ ⟨rfl, fun _ => h⟩

end BihLaw.Findings.Bih4432
