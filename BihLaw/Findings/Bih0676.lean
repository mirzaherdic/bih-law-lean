import BihLaw.Defects

/-!
# BIH-0676: the ban on a health institution that advertises "супротно одредбама члана 180. овог закона", an article on health inspection

Tuzlanski kanton, Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26
applied in `corpus/`, no official consolidated text), čl. 184 st. 1: "… здравствена инспекција … има право и обавезу
забранити рад здравственој установи ако: … и) рекламира обављање стручно медицинских поступака и метода здравствене
заштите, као и друге здравствене услуге које се пружају у здравственој установи, супротно одредбама члана 180. овог
закона;". St. 3 applies the article to private practice accordingly. Formalized in MH-738.

* Čl. 180: st. 1 the competent inspection administration carries out health inspection; st. 2 the cantonal health
  inspector does the work; st. 3 divides it between the federal and the cantonal inspector; st. 4 "У случају стручног
  пропуста здравственог радника или повреде начела етике и медицинске деонтологије, надлежни здравствени инспектор
  уступиће предмет на поступање надлежној комори." Every rule is addressed to the inspection. St. 4 presupposes a breach of
  ethics but forbids none: an unethical advertisement is contrary to the ethics rules, not to st. 4.
* Čl. 166: st. 1 forbids advertising health services, procedures and methods "супротно етичким принципима, као и стручним и
  научним принципима струке"; st. 3 lets results be communicated only at expert meetings and in expert publications; st. 4
  applies the article to health institutions.

**The reading.** The ground is read with the article it names, as in BIH-0578 and BIH-0625: it obliges the inspector to ban an
institution's work, and a ground for such a measure is not extended to conduct it does not name. The intended article is plain
(the federal čl. 198 st. 1 tač. 9 cites the federal čl. 180, on advertising, which is čl. 166 here); with it the ground has cases
(`repaired_live`). Item к) ("из других разлога утврђених законом") is another ground and is not modelled.

Modelling choices.
* A provision is given by whom it addresses and what breaches it. An advertisement is 'супротно' to an article when a
  provision of the article that binds the advertiser is breached by it.
* A situation is an advertisement of health services: the advertiser, and the facts čl. 166 st. 1 and 3 ask about.
  Conduct: whether the inspector bans the work.
-/

namespace BihLaw.Findings.Bih0676

open BihLaw

/-- Whom a provision binds. -/
inductive Addressee where
  | inspection
  /-- a health institution or a private practice -/
  | provider
  deriving DecidableEq

/-- The provisions of the two articles that state a rule. -/
inductive Provision where
  | art180st1 | art180st2 | art180st3 | art180st4
  | art166st1 | art166st3
  deriving DecidableEq

/-- The articles item и) could cite. -/
inductive Article where
  /-- health inspection, the article item и) cites -/
  | art180
  /-- advertising of health services, as a control -/
  | art166
  deriving DecidableEq

def Provision.article : Provision → Article
  | .art166st1 | .art166st3 => .art166
  | _ => .art180

/-- Čl. 166 binds providers (institutions by its st. 4); every paragraph of čl. 180 binds the inspection. -/
def Provision.addressee : Provision → Addressee
  | .art166st1 | .art166st3 => .provider
  | _ => .inspection

/-- An advertisement of procedures, methods or other services provided in a health institution. -/
structure Advertisement where
  /-- the advertiser is a health institution ("здравственој установи") -/
  byInstitution : Bool
  /-- it is contrary to the ethical, expert or scientific principles of the profession (čl. 166 st. 1) -/
  contraryToPrinciples : Bool
  /-- it communicates results outside expert meetings and publications (čl. 166 st. 3) -/
  resultsToPublic : Bool

/-- Whether the advertisement does what the provision forbids an advertiser. The paragraphs of čl. 180 say what the
inspection does; the value given to them does not matter, as they do not bind the advertiser. -/
def Provision.contravened : Provision → Advertisement → Prop
  | .art166st1, a => a.contraryToPrinciples = true
  | .art166st3, a => a.resultsToPublic = true
  | _, _ => True

/-- "супротно одредбама члана N.": some provision of the article binds the advertiser and is contravened. -/
def Contrary (ref : Article) (a : Advertisement) : Prop :=
  ∃ p : Provision, p.article = ref ∧ p.addressee = .provider ∧ p.contravened a

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- čl. 184 st. 1 item и) (quoted above), with the article it cites as a parameter: `ban .art180` is the rule as written.

Conditions encoded: a health institution; it advertises procedures, methods or services (every situation is such an
advertisement); contrary to the cited article. Conduct: whether the inspector bans the work ("има право и обавезу
забранити рад"). -/
def ban (ref : Article) : Norm Advertisement Bool :=
  { source := src "čl. 184 st. 1",
    enacted := 20250821,
    scope := fun a => a.byInstitution = true ∧ Contrary ref a,
    deontic := .duty fun _ banned => banned = true }

/-- No provision of čl. 180 binds an advertiser, so no advertisement is contrary to it and item и) has no case. -/
theorem defect : DeadRule (ban .art180) := by
  intro _ ⟨_, p, hp, ha, _⟩
  cases p <;> first | exact Article.noConfusion hp | exact Addressee.noConfusion ha

/-- Control: read with čl. 166, the ground is live: a clinic advertises a procedure contrary to medical ethics. -/
theorem repaired_live : ¬ DeadRule (ban .art166) :=
  not_deadRule_of_scope (s := ⟨true, true, false⟩) ⟨rfl, .art166st1, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0676
