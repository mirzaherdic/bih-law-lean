import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0228: appeal against a decision of the exposure commission in the shortened procedure: the commission always issues a new decision on the facts it established (RS cadastre rulebook čl. 48a st. 5) vs a new decision only to uphold the appeal, otherwise the appeal goes to the Administration within eight days (Zakon o premjeru i katastru RS čl. 89a st. 5 and 6, after 90/23)

Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog
suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; not an official consolidated text, the corpus's consolidation).
čl. 89a was inserted by 110/16 and replaced by 90/23 (in force 17 October 2023); the text read is the 90/23 one.

Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (Službeni glasnik Republike Srpske
11/14, 25/14, 31/15), made under the law's čl. 179 tač. ž; čl. 48a was inserted by 31/15. Formalized in MH-466.

Law čl. 89a: '(1) Komisija za izlaganje sprovodi i skraćeni postupak u skladu sa Zakonom o opštem upravnom postupku, u
sljedećim slučajevima: … (3) Protiv rješenja iz stava 2. ovog člana može se izjaviti žalba komisiji za izlaganje, u
roku od 15 dana od dana dostavljanja rješenja. (4) U slučaju iz stava 3. ovog člana, komisija za izlaganje obavezno
sprovodi poseban ispitni postupak u skladu sa odredbama Zakona o opštem upravnom postupku i odredbama ovog zakona.
(5) Nakon sprovođenja postupka iz stava 4. ovog člana, komisija za izlaganje može uvažiti zahtjev iz žalbe i donijeti
novo rješenje. (6) Kada komisija za izlaganje koja je donijela rješenje utvrdi da je podnesena žalba dopuštena,
blagovremena i izjavljena od ovlašćenog lica, a nije novim rješenjem zamijenila rješenje koje se žalbom pobija, dužna
je bez odlaganja, a najkasnije u roku od osam dana od dana prijema žalbe, poslati žalbu Republičkoj upravi za geodetske
i imovinsko-pravne poslove na rješavanje.'

Rulebook čl. 48a: '(4) Против рјешења из става 2. овог члана може се изјавити жалба Комисији у року од 15 дана од дана
достављања рјешења. (5) У случају из става 4. овог члана, Комисија обавезно спроводи посебан испитни поступак у складу
са одредбама Закона о премјеру и катастру Републике Српске (“Службени гласник Републике Српске”, број 6/12) и
одредбама овог правилника, те на основу утврђеног чињеничног стања у том поступку доноси ново рјешење.'

Закон о општем управном поступку (RS; Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18), to
which law čl. 89a st. 1 and st. 4 refer: čl. 220 ('Ако орган који је донео решење нађе да је жалба основана, а није
потребно спроводити нов испитни поступак, може се ствар решити друкчије и новим решењем заменити решење које се жалбом
побија.'), čl. 222 ('… првостепени орган је дужан да спроведе тај поступак. Након спровођења поступка првостепени
орган може уважити захтев из жалбе и донети ново решење.') and čl. 223 st. 1 ('Кад орган који је донео решење нађе да
је поднесена жалба допуштена, благовремена и изјављена од овлашћеног лица, а није новим решењем заменио решење које се
жалбом побија, дужан је, без одлагања, а најкасније у року од осам дана од дана пријема жалбе, послати жалбу органу
надлежном за решавање о жалби.').

Modelling choices.
* Situation: the exposure commission decided in the shortened procedure in a case both texts list (law čl. 89a st. 1
  tač. b = rulebook čl. 48a st. 1 tač. б, identical data in the land register and the cadastral record), an appeal to
  the commission was lodged within 15 days by an entitled person and is admissible, the commission has conducted the
  special examination procedure, and on its outcome the appeal is founded or not.
* Conduct: what the commission then does: issue a new decision that upholds the appeal's request, issue a new decision
  that does not (it keeps or otherwise decides the matter against the appellant), or send the appeal to the Uprava.
* Reading of the law (the candidate's doubt 1): st. 5 gives the commission one power to issue a new decision, to
  uphold the appeal ('može uvažiti zahtjev iz žalbe i donijeti novo rješenje'), and st. 6 sends every other admissible
  appeal to the Uprava. Read literally, st. 6 binds only when the commission 'nije novim rješenjem zamijenila' the
  decision, so a new decision against the appellant would escape it; but čl. 89a copies ZUP čl. 222 and čl. 223 almost word
  for word and refers to the ZUP (st. 1, st. 4), and under the ZUP the first-instance body replaces its decision on
  appeal only where it finds the appeal founded (čl. 220, čl. 221 st. 3 'у границама захтева странке', čl. 222);
  deciding an unfounded appeal is the second instance's (law čl. 87 st. 1 names the Uprava as the appeal body for the
  commission's decisions). This reading is written into the law norm's compliance and stated in the explanation.
* Reading of the rulebook: 'на основу утврђеног чињеничног стања у том поступку доноси ново рјешење' obliges a new
  decision in every case, its content following the facts established: upholding the appeal where it is founded, not
  upholding it where it is not. Its words do not confine the new decision to the case of a founded appeal.
* Kind: both texts oblige (st. 6 'dužna je'; 'обавезно спроводи … доноси'), so the pair is two duties: recorded as a
  `duty_conflict` (the candidate had `permission_conflict`).
* No priority clause: neither provision yields to the other. 90/23 čl. 179v st. 3 keeps existing bylaws in application
  'do usklađivanja'; it does not let the bylaw prevail over the law (no 'bez obzira na', no yield clause in čl. 89a),
  and it keeps the rulebook governing, so both norms govern today.
-/

namespace BihLaw.Findings.Bih0228

/-- An appeal against a decision of the exposure commission in the shortened procedure. -/
structure Appeal where
  /-- The commission decided in the shortened procedure in a case both texts list (law čl. 89a st. 1 tač. b, rulebook
  čl. 48a st. 1 tač. б) and delivered the decision with the temporary property sheet (law st. 2, rulebook st. 2). -/
  shortenedDecision : Bool
  /-- An appeal to the commission was lodged within 15 days of delivery, is admissible and comes from an entitled
  person ('žalba dopuštena, blagovremena i izjavljena od ovlašćenog lica'; law st. 3, st. 6, rulebook st. 4). -/
  admissibleAppeal : Bool
  /-- The commission has conducted the special examination procedure (law st. 4, rulebook st. 5). -/
  examined : Bool
  /-- On the facts established in that procedure the appeal is founded. -/
  founded : Bool
  deriving Repr

/-- What the commission does after the special examination procedure. -/
inductive Response where
  /-- A new decision upholding the appeal's request ('uvažiti zahtjev iz žalbe i donijeti novo rješenje'). -/
  | newDecisionUpholding
  /-- A new decision that does not uphold the appeal (it keeps or otherwise decides the matter against the
  appellant). -/
  | newDecisionOtherwise
  /-- The appeal is sent to the Republic Administration for Geodetic and Property Affairs for decision. -/
  | sendToUprava
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The facts both provisions require, read alike in both. -/
def examinedAppeal (a : Appeal) : Prop :=
  a.shortenedDecision = true ∧ a.admissibleAppeal = true ∧ a.examined = true

/-- Law čl. 89a st. 5: "Nakon sprovođenja postupka iz stava 4. ovog člana, komisija za izlaganje može uvažiti zahtjev
iz žalbe i donijeti novo rješenje.", and st. 6: "Kada komisija za izlaganje koja je donijela rješenje utvrdi da je
podnesena žalba dopuštena, blagovremena i izjavljena od ovlašćenog lica, a nije novim rješenjem zamijenila rješenje koje
se žalbom pobija, dužna je bez odlaganja, a najkasnije u roku od osam dana od dana prijema žalbe, poslati žalbu
Republičkoj upravi za geodetske i imovinsko-pravne poslove na rješavanje.", read with ZUP čl. 220, 222 and 223 (a new
decision on appeal only where the appeal is founded).

Conditions encoded: a shortened-procedure decision; an admissible appeal to the commission; the special procedure
conducted. Compliant: a new decision upholding a founded appeal, or sending the appeal to the Uprava. -/
def lawUpholdOrSend : Norm Appeal Response :=
  { source := lawSource "čl. 89a st. 5, 6"
    scope := examinedAppeal
    deontic := .duty fun a r => (r = .newDecisionUpholding ∧ a.founded = true) ∨ r = .sendToUprava }

/-- Rulebook čl. 48a st. 5: "У случају из става 4. овог члана, Комисија обавезно спроводи посебан испитни поступак у
складу са одредбама Закона … и одредбама овог правилника, те на основу утврђеног чињеничног стања у том поступку доноси
ново рјешење.", with st. 4 ("Против рјешења из става 2. овог члана може се изјавити жалба Комисији у року од 15 дана од
дана достављања рјешења.").

Conditions encoded: the same three. Compliant: a new decision following the facts established: upholding the appeal
where it is founded, not upholding it where it is not. -/
def rulebookNewDecision : Norm Appeal Response :=
  { source := rulebookSource "čl. 48a st. 5"
    scope := examinedAppeal
    deontic := .duty fun a r =>
      (r = .newDecisionUpholding ∧ a.founded = true) ∨ (r = .newDecisionOtherwise ∧ a.founded = false) }

/-- Witness: after the special examination procedure the commission finds an admissible appeal unfounded. -/
def witness : Appeal := { shortenedDecision := true, admissibleAppeal := true, examined := true, founded := false }

theorem collide : Collide rulebookNewDecision lawUpholdOrSend witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro r ⟨h₁, h₂⟩
  cases r <;> simp [witness] at h₁ h₂

/-- The norms collide exactly on examined appeals found unfounded; on a founded appeal a new decision upholding it
honours both. -/
theorem collide_iff (a : Appeal) :
    Collide rulebookNewDecision lawUpholdOrSend a ↔ examinedAppeal a ∧ a.founded = false := by
  constructor
  · intro ⟨⟨h, _⟩, _, hc⟩
    refine ⟨h, ?_⟩
    cases hf : a.founded
    · rfl
    · exact absurd ⟨Or.inl ⟨rfl, hf⟩, Or.inl ⟨rfl, hf⟩⟩ (hc .newDecisionUpholding)
  · intro ⟨h, hf⟩
    refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro r ⟨h₁, h₂⟩
    cases r <;> simp [hf] at h₁ h₂

/-- The witness in words: the commission decided in the shortened procedure on a parcel whose data in the land
register and the cadastral record are identical (law čl. 89a st. 1 tač. b), and a neighbour appealed to it in time. After
the special examination procedure the commission finds the appeal unfounded. Rulebook čl. 48a st. 5 obliges it to issue
a new decision on the facts established, one that does not uphold the appeal. Law čl. 89a lets it issue a new decision
only to uphold the appeal (st. 5) and otherwise obliges it to send the appeal to the Uprava within eight days (st. 6).
No conduct honours both. The rulebook is a bylaw of the law; neither yields to the other, and specialis and posterior do
not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookNewDecision lawUpholdOrSend :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (a : Appeal) (ha : lawUpholdOrSend.applies a) (hb : rulebookNewDecision.applies a) :
    Prevails lawUpholdOrSend rulebookNewDecision a :=
  (superior_beats_posterior (a := lawUpholdOrSend) (b := rulebookNewDecision) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Control: on the literal reading of st. 6 alone (a duty to send the appeal only where no new decision replaced the
one appealed against, whatever its content), a new decision against the appellant honours both texts, and nothing
collides. The finding rests on reading st. 5 with the ZUP as the only power to issue a new decision. -/
def lawLiteral : Norm Appeal Response :=
  { lawUpholdOrSend with
    deontic := .duty fun _ r => r = .newDecisionUpholding ∨ r = .newDecisionOtherwise ∨ r = .sendToUprava }

theorem literal_no_collision (a : Appeal) : ¬ Collide rulebookNewDecision lawLiteral a := by
  intro ⟨_, _, hc⟩
  cases hf : a.founded
  · exact hc .newDecisionOtherwise ⟨Or.inr ⟨rfl, hf⟩, Or.inr (Or.inl rfl)⟩
  · exact hc .newDecisionUpholding ⟨Or.inl ⟨rfl, hf⟩, Or.inl rfl⟩

end BihLaw.Findings.Bih0228
