% graph/en/b1.pl -- B1 English, for a Japanese speaker.
%
% Committed and hand-written, for the reason graph/en/a1.pl gives at
% length: a bilingual dictionary read backwards does not produce a
% translation, so every Japanese gloss below was written for its row. No
% licence reaches this file.
%
% B1 is TOEIC 550-785 (graph/en/ladder.pl). The count it has to meet is
% exit(en, b1, vocabulary(2500, read), ...), CUMULATIVE like A2's: the
% 1,117 words at or below A2 are already in the denominator, so this file
% holds the rest. 1608 rows, which takes the total past 2,500 with a margin
% for whatever a later reading removes.
%
% WHAT CHOSE THESE WORDS. The pool was tools/draft-en.py's: every word of
% hermitdave/FrequencyWords' en_50k down to rank 8,000 that the graph did
% not already hold and that had no mechanical doubt against it, about
% 4,600 words. Each was read and a word was kept if a learner at B1 needs
% it for everyday life, work, the news or giving an opinion. Left out:
% inflections (the graph teaches lemmas), function words (see
% docs/langpop-function-words.md), names, slang and profanity, British
% spellings (the house spelling is American, as a1.pl says), and the
% register the subtitle corpus over-represents -- crime, police and war
% words beyond what the news uses. Every word here is in en_50k, so the
% corpus attests each one; it chose none of them.
%
% About forty rows are words below B1 that A1 and A2 never got: job, life,
% idea, end, still, already, maybe. They are here rather than moved down,
% so that no student's record at a lower rung changes under them.
%
% THE RULES A ROW HAS TO KEEP, all checked by tests/test_langpop.p:
% no Japanese gloss shared with any other English item, and no spelling
% shared with another item of the same kind. Synonyms are where this
% bites, and B1 is mostly synonyms of what A2 taught: huge and enormous,
% prize and award, horrible, dreadful and frightening. Each gets the
% Japanese word that tells it apart (巨大な / 莫大な, 賞 / 表彰,
% 恐ろしい / 悲惨な / ぞっとする), and a pair with no honest way to tell
% them apart lost one of its words (chorus beside choir, racing beside
% race). Katakana is used only where it is the everyday Japanese word
% (アクセス, as a2.pl has アレルギー), never where the loanword means
% something else:
% episode is 放送回, because エピソード is an anecdote.
%
% A JAPANESE READER HAS NOT CHECKED THESE ROWS YET, like the travel phrase
% lists. The glosses were written with care and checked by script for the
% rules above; a native speaker's reading is still owed.

item(Id, word, en, b1, own(b1_list)) :- b1(Id, _, _, _).
form(Id, latin, Word) :- b1(Id, Word, _, _).
gloss(Id, en, En) :- b1(Id, _, En, _).
gloss(Id, ja, Ja) :- b1(Id, _, _, Ja).

% b1(Id, Word, GlossEn, GlossJa).

% --- Work and business -------------------------------------------------
b1(e_access,          'access',          'the right to enter or use',                  'アクセス').
b1(e_administration,  'administration',  'running an organization',                    '運営').
b1(e_advance,         'advance',         'moving forward',                             '前進').
b1(e_agency,          'agency',          'a business that acts for others',            '代理店').
b1(e_agenda,          'agenda',          'a list of things to discuss',                '議題').
b1(e_alarm,           'alarm',           'a warning sound or signal',                  '警報').
b1(e_application,     'application',     'a written request for a job',                '応募').
b1(e_approach,        'approach',        'a way of dealing with a thing',              '取り組み方').
b1(e_approval,        'approval',        'official agreement',                         '承認').
b1(e_architect,       'architect',       'someone who designs buildings',              '建築家').
b1(e_assembly,        'assembly',        'putting parts together',                     '組み立て').
b1(e_assignment,      'assignment',      'a job given to someone',                     '割り当て').
b1(e_assist,          'assist',          'to help someone in a task',                  '補佐する').
b1(e_assistant,       'assistant',       'someone who helps another at work',          '助手').
b1(e_attempt,         'attempt',         'to try to do something',                     '試みる').
b1(e_authority,       'authority',       'the power to give orders',                   '権限').
b1(e_bartender,       'bartender',       'someone who serves drinks at a bar',         'バーテンダー').
b1(e_briefcase,       'briefcase',       'a flat case for papers',                     '書類かばん').
b1(e_campaign,        'campaign',        'a planned set of actions for an aim',        'キャンペーン').
b1(e_challenge,       'challenge',       'something hard to try to do',                '挑戦').
b1(e_chef,            'chef',            'a trained cook in a restaurant',             'シェフ').
b1(e_clerk,           'clerk',           'an office worker who keeps records',         '事務員').
b1(e_coach,           'coach',           'someone who trains a sports team',           'コーチ').
b1(e_commission,      'commission',      'money paid for each sale made',              '歩合').
b1(e_committee,       'committee',       'a group chosen to decide things',            '委員会').
b1(e_competitive,     'competitive',     'trying hard to do better than others',       '競争の激しい').
b1(e_conduct,         'conduct',         'to carry out an activity',                   '実施する').
b1(e_construction,    'construction',    'the building of houses or roads',            '建設').
b1(e_consult,         'consult',         'to ask an expert for advice',                '相談する').
b1(e_contact,         'contact',         'to get in touch with someone',               '連絡する').
b1(e_corporate,       'corporate',       'belonging to a company',                     '企業の').
b1(e_corporation,     'corporation',     'a large company',                            '大企業').
b1(e_counselor,       'counselor',       'someone trained to give advice',             'カウンセラー').
b1(e_database,        'database',        'organized data on a computer',               'データベース').
b1(e_deal,            'deal',            'a business agreement',                       '取引').
b1(e_dealer,          'dealer',          'someone who buys and sells goods',           '販売業者').
b1(e_deputy,          'deputy',          'the person second in charge',                '代理').
b1(e_design,          'design',          'to plan how a thing will look',              '設計する').
b1(e_designer,        'designer',        'someone who plans how things look',          'デザイナー').
b1(e_detail,          'detail',          'a small single fact',                        '詳細').
b1(e_device,          'device',          'a machine made for one job',                 '装置').
b1(e_director,        'director',        'a top manager of a company',                 '取締役').
b1(e_dispatch,        'dispatch',        'to send goods or people off',                '発送する').
b1(e_editor,          'editor',          'someone who prepares texts to publish',      '編集者').
b1(e_efficient,       'efficient',       'working well without waste',                 '効率的な').
b1(e_employment,      'employment',      'having paid work',                           '雇用').
b1(e_engineering,     'engineering',     'designing machines and roads',               '工学').
b1(e_enterprise,      'enterprise',      'a business or project',                      '事業').
b1(e_envelope,        'envelope',        'a paper cover for a letter',                 '封筒').
b1(e_equipment,       'equipment',       'the tools and machines needed',              '設備').
b1(e_establish,       'establish',       'to set up an organization',                  '設立する').
b1(e_execute,         'execute',         'to carry out a plan',                        '実行する').
b1(e_executive,       'executive',       'a senior manager in a company',              '重役').
b1(e_experience,      'experience',      'knowledge got by doing things',              '経験').
b1(e_expert,          'expert',          'someone who knows a field very well',        '専門家').
b1(e_extension,       'extension',       'making something longer',                    '延長').
b1(e_facility,        'facility',        'a building made for a purpose',              '施設').
b1(e_field,           'field',           'an area of study or work',                   '分野').
b1(e_firm,            'firm',            'a business company',                         '企業').
b1(e_focus,           'focus',           'to give all your attention to',              '焦点を合わせる').
b1(e_goal,            'goal',            'what you are trying to reach',               '目標').
b1(e_initiative,      'initiative',      'a new plan to deal with a problem',          '取り組み').
b1(e_inquiry,         'inquiry',         'a question asked to get information',        '問い合わせ').
b1(e_inspection,      'inspection',      'an official careful check',                  '点検').
b1(e_instructor,      'instructor',      'someone who teaches a skill',                '指導員').
b1(e_intend,          'intend',          'to plan to do',                              '意図する').
b1(e_intern,          'intern',          'a student working to learn a job',           'インターン').
b1(e_item,            'item',            'one thing on a list',                        '項目').
b1(e_job,             'job',             'paid work that you do',                      '仕事').
b1(e_labor,           'labor',           'hard work, or workers as a group',           '労働').
b1(e_lack,            'lack',            'not having enough',                          '不足').
b1(e_laptop,          'laptop',          'a small computer you carry',                 'ノートパソコン').
b1(e_launch,          'launch',          'to bring out a new product',                 '発売する').
b1(e_lease,           'lease',           'a contract to rent something',               '賃貸契約').
b1(e_list,            'list',            'names or items written one by one',          'リスト').
b1(e_maintenance,     'maintenance',     'keeping machines in good order',             '整備').
b1(e_material,        'material',        'what a thing is made of',                    '材料').
b1(e_mechanic,        'mechanic',        'someone who repairs engines',                '整備士').
b1(e_model,           'model',           'a small copy of a thing',                    '模型').
b1(e_negotiate,       'negotiate',       'to talk to reach a deal',                    '交渉する').
b1(e_occupation,      'occupation',      'the kind of work you do',                    '職業').
b1(e_operate,         'operate',         'to make a machine work',                     '操作する').
b1(e_opportunity,     'opportunity',     'a good time to do something',                '機会').
b1(e_partner,         'partner',         'someone you share work or life with',        'パートナー').
b1(e_partnership,     'partnership',     'two firms working together',                 '提携').
b1(e_photographer,    'photographer',    'someone who takes pictures',                 '写真家').
b1(e_pilot,           'pilot',           'someone who flies a plane',                  'パイロット').
b1(e_procedure,       'procedure',       'the set way of doing a task',                '手順').
b1(e_process,         'process',         'a series of steps',                          '過程').
b1(e_profession,      'profession',      'a job that needs training',                  '専門職').
b1(e_professional,    'professional',    'doing skilled work for pay',                 'プロの').
b1(e_quit,            'quit',            'to stop doing a job',                        '辞める').
b1(e_rank,            'rank',            'a position in an order',                     '地位').
b1(e_recommendation,  'recommendation',  'advice about what is best',                  '推奨').
b1(e_record,          'record',          'a written account kept for later',           '記録').
b1(e_registration,    'registration',    'putting your name on a list',                '登録手続き').
b1(e_representative,  'representative',  'someone who acts for others',                '代表者').
b1(e_reputation,      'reputation',      'what people think of someone',               '評判').
b1(e_resignation,     'resignation',     'the act of leaving your job',                '辞任').
b1(e_resume,          'resume',          'a list of your jobs and studies',            '履歴書').
b1(e_robot,           'robot',           'a machine that works by itself',             'ロボット').
b1(e_role,            'role',            'the part someone plays',                     '役割').
b1(e_solution,        'solution',        'an answer to a problem',                     '解決策').
b1(e_sponsor,         'sponsor',         'a firm that pays to support an event',       'スポンサー').
b1(e_statement,       'statement',       'something said formally in public',          '声明').
b1(e_step,            'step',            'one stage in a series',                      '段階').
b1(e_stock,           'stock',           'goods kept ready to sell',                   '在庫').
b1(e_strategy,        'strategy',        'a plan to reach a goal',                     '戦略').
b1(e_submit,          'submit',          'to hand in formally',                        '提出する').
b1(e_success,         'success',         'getting what you aimed for',                 '成功').
b1(e_supervisor,      'supervisor',      'someone who watches over workers',           '監督者').
b1(e_surveillance,    'surveillance',    'careful watching of people',                 '監視').
b1(e_survey,          'survey',          'questions asked to many people',             'アンケート').
b1(e_talent,          'talent',          'a natural skill',                            '才能').
b1(e_target,          'target',          'something you aim to hit',                   '標的').
b1(e_transfer,        'transfer',        'to move to another office or job',           '異動する').
b1(e_unemployed,      'unemployed',      'without a job',                              '失業中の').
b1(e_unit,            'unit',            'one single part of a whole',                 '単位').
b1(e_venture,         'venture',         'a new business with some risk',              '新規事業').
b1(e_warehouse,       'warehouse',       'a building where goods are stored',          '倉庫').

% --- Travel and places -------------------------------------------------
b1(e_ahead,           'ahead',           'in front, further on',                       '前方に').
b1(e_aircraft,        'aircraft',        'planes and helicopters',                     '航空機').
b1(e_aisle,           'aisle',           'the path between rows of seats',             '座席の間の通路').
b1(e_anywhere,        'anywhere',        'in any place at all',                        'どこでも').
b1(e_attraction,      'attraction',      'a place visitors come to see',               '名所').
b1(e_avenue,          'avenue',          'a wide street in a city',                    '大通り').
b1(e_backpack,        'backpack',        'a bag carried on the back',                  'リュック').
b1(e_bottom,          'bottom',          'the lowest part',                            '底').
b1(e_brake,           'brake',           'the part that stops a car',                  'ブレーキ').
b1(e_cabin,           'cabin',           'a small wooden house',                       '山小屋').
b1(e_capital,         'capital',         'the main city of a country',                 '首都').
b1(e_center,          'center',          'the middle point',                           '中心').
b1(e_club,            'club',            'a group with a shared interest',             'クラブ').
b1(e_cruise,          'cruise',          'a holiday on a large ship',                  '船旅').
b1(e_destination,     'destination',     'the place you are going to',                 '目的地').
b1(e_distant,         'distant',         'far away',                                   '遠く離れた').
b1(e_downstairs,      'downstairs',      'on a lower floor',                           '下の階で').
b1(e_downtown,        'downtown',        'the center of a city',                       '中心街').
b1(e_edge,            'edge',            'the outer end of a thing',                   '端').
b1(e_elevator,        'elevator',        'a box that lifts people between floors',     'エレベーター').
b1(e_entrance,        'entrance',        'the way in',                                 '入り口').
b1(e_everywhere,      'everywhere',      'in all places',                              '至る所に').
b1(e_exit,            'exit',            'the way out',                                '出口').
b1(e_far,             'far',             'a long way away',                            '遠くに').
b1(e_front,           'front',           'the side that faces forward',                '正面').
b1(e_helicopter,      'helicopter',      'an aircraft with turning blades',            'ヘリコプター').
b1(e_helmet,          'helmet',          'a hard hat to protect the head',             'ヘルメット').
b1(e_identification,  'identification',  'a paper that shows who you are',             '身分証明書').
b1(e_inn,             'inn',             'a small old hotel',                          '宿屋').
b1(e_inside,          'inside',          'the inner part',                             '内側').
b1(e_international,   'international',   'between countries',                          '国際的な').
b1(e_jet,             'jet',             'a fast plane',                               'ジェット機').
b1(e_lane,            'lane',            'one strip of a road',                        '車線').
b1(e_line,            'line',            'a long thin mark',                           '線').
b1(e_lobby,           'lobby',           'the entrance hall of a hotel',               'ロビー').
b1(e_local,           'local',           'of the nearby area',                         '地元の').
b1(e_location,        'location',        'where something is',                         '所在地').
b1(e_lounge,          'lounge',          'a room for waiting and relaxing',            'ラウンジ').
b1(e_middle,          'middle',          'the point halfway between',                  '真ん中').
b1(e_mile,            'mile',            'about 1.6 kilometers',                       'マイル').
b1(e_motel,           'motel',           'a roadside hotel for drivers',               'モーテル').
b1(e_motorcycle,      'motorcycle',      'a two-wheeled motor vehicle',                'バイク').
b1(e_nearby,          'nearby',          'close by',                                   '近くの').
b1(e_nowhere,         'nowhere',         'in no place',                                'どこにも…ない').
b1(e_outside,         'outside',         'the outer part',                             '外側').
b1(e_overseas,        'overseas',        'in or to a foreign country',                 '海外の').
b1(e_passenger,       'passenger',       'someone riding in a vehicle',                '乗客').
b1(e_port,            'port',            'a town with a harbor',                       '港町').
b1(e_rail,            'rail',            'the track a train runs on',                  '線路').
b1(e_railroad,        'railroad',        'a system of trains and tracks',              '鉄道').
b1(e_range,           'range',           'everything between two limits',              '範囲').
b1(e_remote,          'remote',          'far from towns',                             '人里離れた').
b1(e_resort,          'resort',          'a place for holidays',                       'リゾート地').
b1(e_rocket,          'rocket',          'a machine that flies into space',            'ロケット').
b1(e_row,             'row',             'a line of seats side by side',               '列').
b1(e_side,            'side',            'the left or right part',                     '側面').
b1(e_somewhere,       'somewhere',       'in some place',                              'どこかで').
b1(e_space,           'space',           'an empty area',                              '空間').
b1(e_square,          'square',          'an open area in a town',                     '広場').
b1(e_steer,           'steer',           'to control which way a vehicle goes',        '操縦する').
b1(e_subway,          'subway',          'a train under the city',                     '地下鉄').
b1(e_temple,          'temple',          'a building for worship',                     '寺院').
b1(e_terminal,        'terminal',        'a building where trips start or end',        'ターミナル').
b1(e_tire,            'tire',            'the rubber round a wheel',                   'タイヤ').
b1(e_top,             'top',             'the highest part',                           '一番上').
b1(e_transportation,  'transportation',  'moving people or goods',                     '輸送').
b1(e_tunnel,          'tunnel',          'a passage under the ground',                 'トンネル').
b1(e_upstairs,        'upstairs',        'on a higher floor',                          '上の階で').
b1(e_vacation,        'vacation',        'time off for rest or travel',                '休暇').
b1(e_vehicle,         'vehicle',         'a car, bus or truck',                        '車両').
b1(e_visa,            'visa',            'permission to enter a country',              'ビザ').
b1(e_voyage,          'voyage',          'a long journey by sea',                      '航海').
b1(e_yacht,           'yacht',           'a boat for sailing for fun',                 'ヨット').
b1(e_zone,            'zone',            'an area with a special use',                 '地帯').

% --- Health and the body -----------------------------------------------
b1(e_addict,          'addict',          'someone who cannot stop a habit',            '中毒者').
b1(e_addiction,       'addiction',       'being unable to stop a habit',               '依存症').
b1(e_age,             'age',             'how old someone is',                         '年齢').
b1(e_alive,           'alive',           'living',                                     '生きている').
b1(e_ankle,           'ankle',           'the joint between foot and leg',             '足首').
b1(e_appetite,        'appetite',        'the wish to eat',                            '食欲').
b1(e_asleep,          'asleep',          'sleeping',                                   '眠っている').
b1(e_aspirin,         'aspirin',         'a common pill for pain',                     'アスピリン').
b1(e_awake,           'awake',           'not sleeping',                               '目が覚めている').
b1(e_bacteria,        'bacteria',        'tiny living things, some harmful',           '細菌').
b1(e_birth,           'birth',           'being born',                                 '誕生').
b1(e_bleed,           'bleed',           'to lose blood',                              '出血する').
b1(e_blind,           'blind',           'unable to see',                              '目の見えない').
b1(e_brain,           'brain',           'the organ you think with',                   '脳').
b1(e_breath,          'breath',          'air taken into the lungs',                   '息').
b1(e_cheek,           'cheek',           'the side of the face',                       '頬').
b1(e_chest,           'chest',           'the front of the body above the waist',      '胸').
b1(e_chew,            'chew',            'to crush food with teeth',                   '噛む').
b1(e_chin,            'chin',            'the part of the face below the mouth',       'あご先').
b1(e_consciousness,   'consciousness',   'being awake and aware',                      '意識').
b1(e_dead,            'dead',            'no longer living',                           '死んでいる').
b1(e_deaf,            'deaf',            'unable to hear',                             '耳が聞こえない').
b1(e_death,           'death',           'the end of life',                            '死').
b1(e_depression,      'depression',      'an illness of deep sadness',                 'うつ病').
b1(e_diagnosis,       'diagnosis',       'finding what illness someone has',           '診断').
b1(e_disabled,        'disabled',        'having a lasting physical problem',          '障害のある').
b1(e_disease,         'disease',         'an illness',                                 '疾患').
b1(e_disorder,        'disorder',        'an illness of body or mind',                 '障害').
b1(e_dose,            'dose',            'an amount of medicine taken at once',        '服用量').
b1(e_elbow,           'elbow',           'the joint in the middle of the arm',         'ひじ').
b1(e_elderly,         'elderly',         'old, said politely',                         '高齢の').
b1(e_exhausted,       'exhausted',       'extremely tired',                            '疲れ果てた').
b1(e_faint,           'faint',           'to fall down and lose awareness',            '気絶する').
b1(e_fist,            'fist',            'a tightly closed hand',                      '拳').
b1(e_flu,             'flu',             'an illness with fever and aches',            'インフルエンザ').
b1(e_forehead,        'forehead',        'the face above the eyes',                    'おでこ').
b1(e_health,          'health',          'the state of your body',                     '健康').
b1(e_heel,            'heel',            'the back part of the foot',                  'かかと').
b1(e_human,           'human',           'a person',                                   '人間').
b1(e_hunger,          'hunger',          'the need for food',                          '空腹').
b1(e_immune,          'immune',          'protected from a disease',                   '免疫のある').
b1(e_immunity,        'immunity',        'the body\'s power to resist illness',        '免疫').
b1(e_injection,       'injection',       'medicine put in with a needle',              '注射').
b1(e_jaw,             'jaw',             'the bone that moves when you chew',          'あご').
b1(e_kidney,          'kidney',          'an organ that cleans the blood',             '腎臓').
b1(e_life,            'life',            'the time a person is alive',                 '人生').
b1(e_lip,             'lip',             'the edge of the mouth',                      '唇').
b1(e_lung,            'lung',            'an organ for breathing',                     '肺').
b1(e_medical,         'medical',         'about medicine and treatment',               '医療の').
b1(e_mental,          'mental',          'about the mind',                             '精神的な').
b1(e_neck,            'neck',            'the part between head and body',             '首').
b1(e_organ,           'organ',           'a body part with a job',                     '臓器').
b1(e_physical,        'physical',        'about the body',                             '身体的な').
b1(e_physically,      'physically',      'in the body',                                '身体的に').
b1(e_physician,       'physician',       'a medical doctor',                           '内科医').
b1(e_pregnancy,       'pregnancy',       'carrying a baby inside',                     '妊娠').
b1(e_pregnant,        'pregnant',        'going to have a baby',                       '妊娠している').
b1(e_prescription,    'prescription',    'a doctor\'s order for medicine',             '処方箋').
b1(e_protein,         'protein',         'a food part that builds the body',           'たんぱく質').
b1(e_psychiatrist,    'psychiatrist',    'a doctor for mental illness',                '精神科医').
b1(e_rash,            'rash',            'red spots on the skin',                      '発疹').
b1(e_scar,            'scar',            'a mark left by an old wound',                '傷跡').
b1(e_sore,            'sore',            'painful to touch',                           'ひりひりする').
b1(e_spine,           'spine',           'the line of bones down the back',            '背骨').
b1(e_strength,        'strength',        'being strong',                               '強さ').
b1(e_suicide,         'suicide',         'killing yourself',                           '自殺').
b1(e_surgeon,         'surgeon',         'a doctor who operates',                      '外科医').
b1(e_sweat,           'sweat',           'water that comes out of the skin',           '汗').
b1(e_sweaty,          'sweaty',          'wet from sweating',                          '汗ばんだ').
b1(e_therapist,       'therapist',       'someone who treats by therapy',              'セラピスト').
b1(e_tobacco,         'tobacco',         'dried leaves that are smoked',               'たばこ').
b1(e_toe,             'toe',             'one of the parts at the end of a foot',      '足の指').
b1(e_tongue,          'tongue',          'the part of the mouth that tastes',          '舌').
b1(e_transplant,      'transplant',      'moving an organ into another body',          '移植').
b1(e_trauma,          'trauma',          'a deep shock to the mind',                   '心の傷').
b1(e_unconscious,     'unconscious',     'not awake, as after a blow',                 '意識不明の').
b1(e_virus,           'virus',           'a tiny thing that causes illness',           'ウイルス').
b1(e_vision,          'vision',          'the ability to see',                         '視力').
b1(e_vomit,           'vomit',           'to bring food up from the stomach',          '嘔吐する').
b1(e_vulnerable,      'vulnerable',      'easily hurt',                                '傷つきやすい').
b1(e_wheelchair,      'wheelchair',      'a chair with wheels for the sick',           '車いす').
b1(e_wrist,           'wrist',           'the joint between hand and arm',             '手首').
b1(e_x_ray,           'x-ray',           'a photo of the inside of the body',          'レントゲン').

% --- Money and shopping ------------------------------------------------
b1(e_asset,           'asset',           'something of value that you own',            '資産').
b1(e_auction,         'auction',         'a sale to the highest bidder',               '競売').
b1(e_bet,             'bet',             'to risk money on a result',                  '賭ける').
b1(e_bid,             'bid',             'an offer of a price',                        '入札').
b1(e_bill,            'bill',            'the money you owe for a meal',               '勘定').
b1(e_billion,         'billion',         'a thousand million',                         '10億').
b1(e_casino,          'casino',          'a place to play games for money',            'カジノ').
b1(e_cent,            'cent',            'one hundredth of a dollar',                  'セント').
b1(e_charge,          'charge',          'the price asked for a service',              '料金').
b1(e_clothing,        'clothing',        'clothes as a group',                         '衣類').
b1(e_cotton,          'cotton',          'cloth made from a plant',                    '綿').
b1(e_deposit,         'deposit',         'money put into a bank',                      '預金').
b1(e_diamond,         'diamond',         'a hard, clear jewel',                        'ダイヤモンド').
b1(e_dollar,          'dollar',          'the money of the US',                        'ドル').
b1(e_donation,        'donation',        'money given to help others',                 '寄付').
b1(e_economic,        'economic',        'about trade and money',                      '経済の').
b1(e_economy,         'economy',         'a country\'s trade and money',               '経済').
b1(e_fake,            'fake',            'not real, made to trick',                    '偽の').
b1(e_fancy,           'fancy',           'expensive and stylish',                      '高級な').
b1(e_fee,             'fee',             'money paid for a service',                   '手数料').
b1(e_figure,          'figure',          'a number',                                   '数字').
b1(e_finance,         'finance',         'the management of money',                    '財務').
b1(e_financial,       'financial',       'to do with money',                           '金銭的な').
b1(e_fraud,           'fraud',           'cheating people for money',                  '詐欺行為').
b1(e_fund,            'fund',            'money kept for a purpose',                   '基金').
b1(e_gain,            'gain',            'to get more of something',                   '得る').
b1(e_gambling,        'gambling',        'playing games for money',                    '賭け事').
b1(e_greed,           'greed',           'wanting more than you need',                 '強欲').
b1(e_grocery,         'grocery',         'a shop selling food',                        '食料品店').
b1(e_income,          'income',          'money you earn',                             '収入').
b1(e_inheritance,     'inheritance',     'what you receive when someone dies',         '遺産').
b1(e_jewelry,         'jewelry',         'rings, necklaces and the like',              '宝石類').
b1(e_leather,         'leather',         'animal skin made into material',             '革').
b1(e_lottery,         'lottery',         'a game of chance to win money',              '宝くじ').
b1(e_luxury,          'luxury',          'great comfort that costs a lot',             'ぜいたく').
b1(e_mall,            'mall',            'a large building full of shops',             'ショッピングモール').
b1(e_mortgage,        'mortgage',        'a loan to buy a home',                       '住宅ローン').
b1(e_necklace,        'necklace',        'a chain worn round the neck',                'ネックレス').
b1(e_outfit,          'outfit',          'a set of clothes worn together',             '服装').
b1(e_owe,             'owe',             'to have to pay back',                        '借りがある').
b1(e_pearl,           'pearl',           'a white jewel from the sea',                 '真珠').
b1(e_percent,         'percent',         'parts in each hundred',                      'パーセント').
b1(e_precious,        'precious',        'of great value',                             '貴重な').
b1(e_prize,           'prize',           'something won in a contest',                 '賞').
b1(e_property,        'property',        'things or land you own',                     '財産').
b1(e_purse,           'purse',           'a woman\'s handbag',                         'ハンドバッグ').
b1(e_quarter,         'quarter',         'one of four equal parts',                    '4分の1').
b1(e_repay,           'repay',           'to pay back',                                '返済する').
b1(e_reward,          'reward',          'something given in return',                  '報酬').
b1(e_scam,            'scam',            'a trick to steal money',                     '詐欺').
b1(e_spare,           'spare',           'extra, kept in case',                        '予備の').
b1(e_sum,             'sum',             'an amount of money',                         '金額').
b1(e_treasure,        'treasure',        'gold, jewels and riches',                    '宝物').
b1(e_underwear,       'underwear',       'clothes worn next to the skin',              '下着').
b1(e_worth,           'worth',           'having a value of',                          'の価値がある').

% --- School and study --------------------------------------------------
b1(e_absence,         'absence',         'being away from class',                      '欠席').
b1(e_academy,         'academy',         'a school for special training',              '学院').
b1(e_analysis,        'analysis',        'a close study of the parts',                 '分析').
b1(e_biology,         'biology',         'the study of living things',                 '生物学').
b1(e_chemical,        'chemical',        'a substance made by chemistry',              '化学物質').
b1(e_chemistry,       'chemistry',       'the science of substances',                  '化学').
b1(e_concentrate,     'concentrate',     'to give all your attention',                 '集中する').
b1(e_concentration,   'concentration',   'keeping your mind on one thing',             '集中力').
b1(e_corridor,        'corridor',        'a long passage in a building',               '通路').
b1(e_define,          'define',          'to say exactly what a word means',           '定義する').
b1(e_definition,      'definition',      'what a word means, in words',                '定義').
b1(e_description,     'description',     'words that tell what it is like',            '描写').
b1(e_determine,       'determine',       'to find out exactly',                        '割り出す').
b1(e_discipline,      'discipline',      'control by rules',                           '規律').
b1(e_edition,         'edition',         'one printing of a book',                     '版').
b1(e_elementary,      'elementary',      'simple, at the first stage',                 '初歩的な').
b1(e_error,           'error',           'a mistake',                                  '誤り').
b1(e_experiment,      'experiment',      'a test to find something out',               '実験').
b1(e_glue,            'glue',            'a sticky stuff that joins things',           '接着剤').
b1(e_handwriting,     'handwriting',     'writing done with a pen',                    '手書き').
b1(e_identify,        'identify',        'to find out who or what',                    '特定する').
b1(e_ink,             'ink',             'colored liquid for writing',                 'インク').
b1(e_institute,       'institute',       'a place for study or research',              '研究所').
b1(e_intellectual,    'intellectual',    'using the mind to think',                    '知的な').
b1(e_intelligent,     'intelligent',     'good at thinking',                           '知能の高い').
b1(e_laboratory,      'laboratory',      'a room for science work',                    '実験室').
b1(e_lecture,         'lecture',         'a long talk to teach a class',               '講義').
b1(e_literature,      'literature',      'novels, poems and plays',                    '文学').
b1(e_math,            'math',            'the study of numbers',                       '数学').
b1(e_method,          'method',          'a way of doing something',                   '方法').
b1(e_physics,         'physics',         'the science of force and energy',            '物理学').
b1(e_principal,       'principal',       'the head of a school',                       '校長').
b1(e_psychology,      'psychology',      'the study of the mind',                      '心理学').
b1(e_reference,       'reference',       'a source of information',                    '参照').
b1(e_scientific,      'scientific',      'of or by science',                           '科学的な').
b1(e_scientist,       'scientist',       'someone who works in science',               '科学者').
b1(e_scissors,        'scissors',        'a tool with two blades for cutting',         'はさみ').
b1(e_semester,        'semester',        'half of a school year',                      '学期').
b1(e_talented,        'talented',        'with natural skill',                         '才能のある').
b1(e_technique,       'technique',       'a special way of doing a skill',             '技法').
b1(e_term,            'term',            'a word used in a subject',                   '用語').

% --- Home and daily life -----------------------------------------------
b1(e_adult,           'adult',           'a grown-up person',                          '大人').
b1(e_alcohol,         'alcohol',         'drinks like beer and wine',                  'アルコール').
b1(e_anniversary,     'anniversary',     'the same date as a past event',              '記念日').
b1(e_attic,           'attic',           'a room under the roof',                      '屋根裏').
b1(e_backyard,        'backyard',        'the land behind a house',                    '裏庭').
b1(e_bake,            'bake',            'to cook in an oven',                         '焼く').
b1(e_balcony,         'balcony',         'a platform outside an upper room',           'バルコニー').
b1(e_barn,            'barn',            'a farm building for animals or hay',         '納屋').
b1(e_base,            'base',            'the bottom part that holds up',              '土台').
b1(e_bath,            'bath',            'washing your body in a tub',                 '入浴').
b1(e_bean,            'bean',            'a seed eaten as food',                       '豆').
b1(e_beef,            'beef',            'meat from a cow',                            '牛肉').
b1(e_bin,             'bin',             'a container for trash',                      'ゴミ箱').
b1(e_bracelet,        'bracelet',        'a band worn on the wrist',                   'ブレスレット').
b1(e_brick,           'brick',           'a block of baked clay for building',         'れんが').
b1(e_bucket,          'bucket',          'an open container with a handle',            'バケツ').
b1(e_cage,            'cage',            'a box of bars for animals',                  '檻').
b1(e_calendar,        'calendar',        'a chart of days and months',                 'カレンダー').
b1(e_cherry,          'cherry',          'a small round red fruit',                    'さくらんぼ').
b1(e_chili,           'chili',           'a small very hot pepper',                    '唐辛子').
b1(e_cigarette,       'cigarette',       'rolled tobacco for smoking',                 '紙巻きたばこ').
b1(e_cloth,           'cloth',           'material for making clothes',                '布').
b1(e_collar,          'collar',          'the part of a shirt round the neck',         '襟').
b1(e_concrete,        'concrete',        'a hard building material',                   'コンクリート').
b1(e_container,       'container',       'a box or jar that holds things',             '容器').
b1(e_cord,            'cord',            'a wire that carries power',                  'コード').
b1(e_corn,            'corn',            'a tall plant with yellow seeds',             'トウモロコシ').
b1(e_cozy,            'cozy',            'warm and comfortable',                       '居心地のよい').
b1(e_curry,           'curry',           'a spicy dish with sauce',                    'カレー').
b1(e_divorced,        'divorced',        'no longer married',                          '離婚した').
b1(e_engagement,      'engagement',      'a promise to marry',                         '婚約').
b1(e_fire,            'fire',            'flames and heat',                            '火').
b1(e_flavor,          'flavor',          'the taste of a food',                        '風味').
b1(e_fold,            'fold',            'to bend paper or cloth over',                '畳む').
b1(e_foster,          'foster',          'to bring up a child not your own',           '里親として育てる').
b1(e_fry,             'fry',             'to cook in hot oil',                         '揚げる').
b1(e_garlic,          'garlic',          'a strong-tasting plant used in food',        'にんにく').
b1(e_ginger,          'ginger',          'a hot-tasting root',                         '生姜').
b1(e_grandson,        'grandson',        'your son\'s or daughter\'s son',             '孫息子').
b1(e_grill,           'grill',           'to cook over direct heat',                   '網焼きにする').
b1(e_groom,           'groom',           'a man on his wedding day',                   '花婿').
b1(e_gum,             'gum',             'candy you chew and do not eat',              'ガム').
b1(e_hallway,         'hallway',         'a passage inside a house',                   '廊下').
b1(e_hammer,          'hammer',          'a tool for hitting nails',                   '金づち').
b1(e_hose,            'hose',            'a long tube for water',                      'ホース').
b1(e_interior,        'interior',        'the inside of a building',                   '内装').
b1(e_jacket,          'jacket',          'a short coat',                               '上着').
b1(e_jar,             'jar',             'a glass container with a lid',               '瓶').
b1(e_jeans,           'jeans',           'trousers made of denim',                     'ジーンズ').
b1(e_knot,            'knot',            'a tied join in string',                      '結び目').
b1(e_ladder,          'ladder',          'steps you carry and climb',                  'はしご').
b1(e_laundry,         'laundry',         'clothes to be washed',                       '洗濯物').
b1(e_lemon,           'lemon',           'a sour yellow fruit',                        'レモン').
b1(e_lemonade,        'lemonade',        'a drink made with lemons',                   'レモネード').
b1(e_lid,             'lid',             'a cover for a pot or box',                   'ふた').
b1(e_light,           'light',           'what lets us see',                           '光').
b1(e_lighter,         'lighter',         'a small thing for making a flame',           'ライター').
b1(e_lighting,        'lighting',        'the lights in a room',                       '照明').
b1(e_lipstick,        'lipstick',        'color for the lips',                         '口紅').
b1(e_mail,            'mail',            'letters sent by post',                       '郵便').
b1(e_mask,            'mask',            'a cover for the face',                       'マスク').
b1(e_mattress,        'mattress',        'the soft part of a bed',                     'マットレス').
b1(e_mess,            'mess',            'an untidy, dirty state',                     '散らかった状態').
b1(e_mint,            'mint',            'a plant with a fresh cool taste',            'ミント').
b1(e_mold,            'mold',            'a fur that grows on damp things',            'かび').
b1(e_mug,             'mug',             'a tall cup with a handle',                   'マグカップ').
b1(e_mustard,         'mustard',         'a yellow sauce with a hot taste',            'からし').
b1(e_nail,            'nail',            'a thin metal pin hit in with a hammer',      '釘').
b1(e_nephew,          'nephew',          'your brother\'s or sister\'s son',           '甥').
b1(e_niece,           'niece',           'your brother\'s or sister\'s daughter',      '姪').
b1(e_nut,             'nut',             'a hard-shelled seed you can eat',            '木の実').
b1(e_olive,           'olive',           'a small oily fruit',                         'オリーブ').
b1(e_organic,         'organic',         'grown without chemicals',                    '有機の').
b1(e_oven,            'oven',            'a hot box for baking',                       'オーブン').
b1(e_pan,             'pan',             'a flat metal dish for frying',               'フライパン').
b1(e_peanut,          'peanut',          'a small nut in a shell',                     'ピーナッツ').
b1(e_peel,            'peel',            'to take the skin off fruit',                 '皮をむく').
b1(e_pepper,          'pepper',          'a hot black spice',                          'こしょう').
b1(e_perfume,         'perfume',         'a liquid that smells nice',                  '香水').
b1(e_pet,             'pet',             'an animal kept at home',                     'ペット').
b1(e_pipe,            'pipe',            'a tube for water or gas',                    '配管').
b1(e_plastic,         'plastic',         'a light material made from oil',             'プラスチック').
b1(e_plug,            'plug',            'it joins a machine to power',                'プラグ').
b1(e_popcorn,         'popcorn',         'corn heated until it bursts',                'ポップコーン').
b1(e_porch,           'porch',           'a covered space at a front door',            '玄関ポーチ').
b1(e_pot,             'pot',             'a deep round pan for cooking',               '鍋').
b1(e_privacy,         'privacy',         'being free from others watching',            'プライバシー').
b1(e_pumpkin,         'pumpkin',         'a large round orange vegetable',             'かぼちゃ').
b1(e_puppy,           'puppy',           'a young dog',                                '子犬').
b1(e_ranch,           'ranch',           'a large farm for cattle',                    '牧場').
b1(e_raw,             'raw',             'not cooked',                                 '生の').
b1(e_recipe,          'recipe',          'steps for cooking a dish',                   'レシピ').
b1(e_refrigerator,    'refrigerator',    'a cold box for keeping food',                '冷蔵庫').
b1(e_relative,        'relative',        'a member of your family',                    '親戚').
b1(e_residence,       'residence',       'the place where one lives',                  '住居').
b1(e_rub,             'rub',             'to press and move over a surface',           'こする').
b1(e_rug,             'rug',             'a small carpet',                             '敷物').
b1(e_sausage,         'sausage',         'meat in a long skin',                        'ソーセージ').
b1(e_scarf,           'scarf',           'cloth worn round the neck',                  'スカーフ').
b1(e_silk,            'silk',            'smooth cloth made by worms',                 '絹').
b1(e_sister_in_law,   'sister-in-law',   'your husband\'s or wife\'s sister',          '義理の姉妹').
b1(e_sleeve,          'sleeve',          'the arm part of a shirt',                    '袖').
b1(e_slice,           'slice',           'a thin flat piece cut off',                  '一切れ').
b1(e_snack,           'snack',           'a small quick meal',                         '軽食').
b1(e_soda,            'soda',            'a sweet fizzy drink',                        '炭酸飲料').
b1(e_sofa,            'sofa',            'a soft seat for several people',             'ソファー').
b1(e_son_in_law,      'son-in-law',      'your daughter\'s husband',                   '娘婿').
b1(e_spaghetti,       'spaghetti',       'long thin pasta',                            'スパゲッティ').
b1(e_spice,           'spice',           'a dried plant part that adds taste',         '香辛料').
b1(e_steak,           'steak',           'a thick slice of beef',                      'ステーキ').
b1(e_stew,            'stew',            'meat and vegetables cooked slowly',          'シチュー').
b1(e_stir,            'stir',            'to mix with a spoon',                        'かき混ぜる').
b1(e_stove,           'stove',           'a kitchen thing you cook on',                'コンロ').
b1(e_straw,           'straw',           'a thin tube for drinking',                   'ストロー').
b1(e_strawberry,      'strawberry',      'a small red fruit with seeds',               'いちご').
b1(e_suit,            'suit',            'a jacket and trousers that match',           'スーツ').
b1(e_sushi,           'sushi',           'rice with raw fish',                         '寿司').
b1(e_sweater,         'sweater',         'a warm knitted top',                         'セーター').
b1(e_sweep,           'sweep',           'to clean with a brush',                      '掃く').
b1(e_t_shirt,         't-shirt',         'a light top with short sleeves',             'Tシャツ').
b1(e_terrace,         'terrace',         'a flat area outside a house',                'テラス').
b1(e_tidy,            'tidy',            'neat and in order',                          '片付いた').
b1(e_tube,            'tube',            'a long hollow cylinder',                     '筒').
b1(e_tuna,            'tuna',            'a large sea fish often eaten',               'マグロ').
b1(e_twin,            'twin',            'one of two children born together',          '双子').
b1(e_wardrobe,        'wardrobe',        'a tall cupboard for clothes',                '洋服だんす').
b1(e_whiskey,         'whiskey',         'a strong drink made from grain',             'ウイスキー').
b1(e_widow,           'widow',           'a woman whose husband has died',             '未亡人').
b1(e_wipe,            'wipe',            'to clean with a cloth',                      '拭く').

% --- Society, law and government ---------------------------------------
b1(e_abuse,           'abuse',           'cruel treatment of someone',                 '虐待').
b1(e_accuse,          'accuse',          'to say someone did wrong',                   '告発する').
b1(e_alliance,        'alliance',        'an agreement to work together',              '同盟').
b1(e_ambassador,      'ambassador',      'a country\'s top official abroad',           '大使').
b1(e_appeal,          'appeal',          'a strong request for help',                  '訴え').
b1(e_assault,         'assault',         'a violent attack on a person',               '暴行').
b1(e_association,     'association',     'a group with a shared aim',                  '協会').
b1(e_attorney,        'attorney',        'a lawyer',                                   '弁護人').
b1(e_autopsy,         'autopsy',         'a medical exam of a dead body',              '検死').
b1(e_bail,            'bail',            'money paid to free someone until trial',     '保釈金').
b1(e_barrier,         'barrier',         'something that blocks the way',              '障壁').
b1(e_battle,          'battle',          'a fight between armies',                     '戦闘').
b1(e_betray,          'betray',          'to be disloyal to',                          '裏切る').
b1(e_bible,           'bible',           'the holy book of Christians',                '聖書').
b1(e_blade,           'blade',           'the cutting edge of a knife',                '刃').
b1(e_candidate,       'candidate',       'someone trying to be chosen',                '候補者').
b1(e_capture,         'capture',         'to catch and hold',                          '捕らえる').
b1(e_case,            'case',            'a matter the police look into',              '事件').
b1(e_cemetery,        'cemetery',        'a place where the dead are buried',          '墓地').
b1(e_ceremony,        'ceremony',        'a formal public event',                      '式典').
b1(e_chaos,           'chaos',           'complete disorder',                          '大混乱').
b1(e_civil,           'civil',           'not military or religious',                  '民間の').
b1(e_civilian,        'civilian',        'a person not in the army',                   '民間人').
b1(e_civilization,    'civilization',    'an advanced human society',                  '文明').
b1(e_coffin,          'coffin',          'a box for a dead body',                      '棺').
b1(e_confession,      'confession',      'saying that you did wrong',                  '自白').
b1(e_conflict,        'conflict',        'a serious disagreement or fight',            '対立').
b1(e_consent,         'consent',         'permission to do something',                 '同意').
b1(e_conspiracy,      'conspiracy',      'a secret plan to do wrong',                  '陰謀').
b1(e_constitution,    'constitution',    'the basic laws of a country',                '憲法').
b1(e_corpse,          'corpse',          'a dead body',                                '死体').
b1(e_corruption,      'corruption',      'dishonest use of power for money',           '汚職').
b1(e_council,         'council',         'a group elected to run a town',              '議会').
b1(e_crisis,          'crisis',          'a time of great danger',                     '危機').
b1(e_defeat,          'defeat',          'to win against',                             '破る').
b1(e_defense,         'defense',         'protection from attack',                     '防衛').
b1(e_democracy,       'democracy',       'rule by the people\'s vote',                 '民主主義').
b1(e_democratic,      'democratic',      'run by the votes of the people',             '民主的な').
b1(e_destruction,     'destruction',     'great damage that ruins',                    '壊滅').
b1(e_detective,       'detective',       'police officer who solves crimes',           '刑事').
b1(e_dignity,         'dignity',         'being worth respect',                        '尊厳').
b1(e_disaster,        'disaster',        'a sudden event causing great harm',          '災害').
b1(e_divorce,         'divorce',         'the legal end of a marriage',                '離婚').
b1(e_education,       'education',       'teaching and learning',                      '教育').
b1(e_elder,           'elder',           'an older and respected person',              '年長者').
b1(e_embassy,         'embassy',         'a country\'s office in another land',        '大使館').
b1(e_emergency,       'emergency',       'a sudden dangerous situation',               '緊急事態').
b1(e_enemy,           'enemy',           'someone who fights against you',             '敵').
b1(e_enforcement,     'enforcement',     'making people obey the law',                 '取り締まり').
b1(e_evacuate,        'evacuate',        'to move people away from danger',            '避難させる').
b1(e_event,           'event',           'something important that happens',           '行事').
b1(e_evidence,        'evidence',        'facts that prove something',                 '証拠').
b1(e_explode,         'explode',         'to burst violently',                         '爆発する').
b1(e_explosion,       'explosion',       'a sudden loud burst',                        '爆発').
b1(e_female,          'female',          'of women or girls',                          '女性の').
b1(e_funeral,         'funeral',         'the ceremony after a death',                 '葬式').
b1(e_generation,      'generation',      'people born around the same time',           '世代').
b1(e_global,          'global',          'of the whole world',                         '世界的な').
b1(e_god,             'god',             'the being people worship',                   '神').
b1(e_gossip,          'gossip',          'talk about other people\'s lives',           'うわさ話').
b1(e_governor,        'governor',        'the elected head of a state',                '知事').
b1(e_guard,           'guard',           'someone who protects a place',               '警備員').
b1(e_gun,             'gun',             'a weapon that fires bullets',                '銃').
b1(e_homicide,        'homicide',        'the killing of a person',                    '殺人事件').
b1(e_honor,           'honor',           'great respect and good name',                '名誉').
b1(e_hostage,         'hostage',         'a person held until demands are met',        '人質').
b1(e_humanity,        'humanity',        'all people together',                        '人類').
b1(e_identity,        'identity',        'who someone is',                             '身元').
b1(e_illegal,         'illegal',         'against the law',                            '違法な').
b1(e_immigration,     'immigration',     'people coming to live in a country',         '移民').
b1(e_incident,        'incident',        'something that happens, often bad',          '出来事').
b1(e_individual,      'individual',      'a single person',                            '個人').
b1(e_injustice,       'injustice',       'unfair treatment',                           '不公正').
b1(e_innocent,        'innocent',        'not guilty of a crime',                      '無実の').
b1(e_institution,     'institution',     'a large public organization',                '機関').
b1(e_investigation,   'investigation',   'a careful search for facts',                 '捜査').
b1(e_investigator,    'investigator',    'someone who looks into a case',              '調査員').
b1(e_justice,         'justice',         'fair treatment by the law',                  '正義').
b1(e_kidnapping,      'kidnapping',      'taking a person away by force',              '誘拐').
b1(e_majority,        'majority',        'most of a group',                            '大多数').
b1(e_male,            'male',            'of men or boys',                             '男性の').
b1(e_marriage,        'marriage',        'being husband and wife',                     '結婚生活').
b1(e_marry,           'marry',           'to become husband or wife',                  '結婚する').
b1(e_mayor,           'mayor',           'the elected head of a city',                 '市長').
b1(e_memorial,        'memorial',        'something to remember the dead',             '記念碑').
b1(e_military,        'military',        'about soldiers and armies',                  '軍事の').
b1(e_minister,        'minister',        'a member of the government',                 '大臣').
b1(e_ministry,        'ministry',        'a government department',                    '省').
b1(e_moral,           'moral',           'about right and wrong',                      '道徳的な').
b1(e_murder,          'murder',          'killing a person on purpose',                '殺人').
b1(e_nation,          'nation',          'a country and its people',                   '国家').
b1(e_national,        'national',        'of a whole country',                         '全国の').
b1(e_nuclear,         'nuclear',         'using the power of atoms',                   '核の').
b1(e_oath,            'oath',            'a formal promise',                           '誓い').
b1(e_objection,       'objection',       'a statement against something',              '異議').
b1(e_obligation,      'obligation',      'something you must do',                      '責務').
b1(e_offense,         'offense',         'an act against the law',                     '違法行為').
b1(e_order,           'order',           'a request for goods or food',                '注文').
b1(e_patrol,          'patrol',          'going round an area to guard it',            '巡回').
b1(e_petition,        'petition',        'a request signed by many people',            '請願書').
b1(e_politician,      'politician',      'someone in politics as a job',               '政治家').
b1(e_pray,            'pray',            'to speak to God',                            '祈る').
b1(e_prayer,          'prayer',          'words said to God',                          '祈り').
b1(e_president,       'president',       'the elected head of a country',              '大統領').
b1(e_privilege,       'privilege',       'a special right for a few',                  '特権').
b1(e_professor,       'professor',       'a senior university teacher',                '教授').
b1(e_proof,           'proof',           'something that shows a fact is true',        '証明').
b1(e_prosecutor,      'prosecutor',      'the lawyer who accuses in court',            '検察官').
b1(e_reform,          'reform',          'a change to make a system better',           '改革').
b1(e_relationship,    'relationship',    'the way people are connected',               '人間関係').
b1(e_religious,       'religious',       'to do with religion',                        '宗教的な').
b1(e_republic,        'republic',        'a country with no king or queen',            '共和国').
b1(e_rescue,          'rescue',          'to save from danger',                        '救助する').
b1(e_resident,        'resident',        'someone who lives in a place',               '住民').
b1(e_resist,          'resist',          'to fight against',                           '抵抗する').
b1(e_resistance,      'resistance',      'fighting against something',                 '抵抗').
b1(e_retreat,         'retreat',         'to move back away from danger',              '退却する').
b1(e_reunion,         'reunion',         'a meeting after a long time',                '再会').
b1(e_revolution,      'revolution',      'a sudden change of government',              '革命').
b1(e_riot,            'riot',            'violent disorder by a crowd',                '暴動').
b1(e_robbery,         'robbery',         'taking money by force',                      '強盗').
b1(e_ruthless,        'ruthless',        'cruel, caring nothing for others',           '冷酷な').
b1(e_sacred,          'sacred',          'holy',                                       '神聖な').
b1(e_security,        'security',        'protection against crime',                   '警備').
b1(e_social,          'social',          'about people living together',               '社会的な').
b1(e_spiritual,       'spiritual',       'of the soul, not the body',                  '霊的な').
b1(e_stab,            'stab',            'to push a knife into',                       '刺す').
b1(e_summit,          'summit',          'a meeting of world leaders',                 '首脳会談').
b1(e_surrender,       'surrender',       'to give up in a fight',                      '降伏する').
b1(e_survival,        'survival',        'staying alive',                              '生存').
b1(e_survivor,        'survivor',        'someone who stays alive',                    '生存者').
b1(e_suspect,         'suspect',         'someone thought to be guilty',               '容疑者').
b1(e_teenager,        'teenager',        'a person aged 13 to 19',                     '十代の若者').
b1(e_territory,       'territory',       'land ruled by a country',                    '領土').
b1(e_terrorist,       'terrorist',       'someone who uses violence for politics',     'テロリスト').
b1(e_testify,         'testify',         'to speak as a witness in court',             '証言する').
b1(e_testimony,       'testimony',       'what a witness says in court',               '証言').
b1(e_tragedy,         'tragedy',         'a very sad event',                           '悲劇').
b1(e_traitor,         'traitor',         'someone who betrays their side',             '裏切り者').
b1(e_trigger,         'trigger',         'the part of a gun you pull',                 '引き金').
b1(e_urban,           'urban',           'of a city',                                  '都市の').
b1(e_vet,             'vet',             'an animal doctor',                           '獣医').
b1(e_victim,          'victim',          'someone hurt by a crime',                    '被害者').
b1(e_victory,         'victory',         'winning a fight or game',                    '勝利').
b1(e_violation,       'violation',       'breaking a rule or law',                     '違反').
b1(e_violence,        'violence',        'the use of force to hurt',                   '暴力').
b1(e_vow,             'vow',             'to promise seriously',                       '誓約する').
b1(e_weapon,          'weapon',          'a thing used to hurt',                       '武器').
b1(e_wedding,         'wedding',         'the ceremony of marrying',                   '結婚式').
b1(e_welfare,         'welfare',         'help for people in need',                    '福祉').
b1(e_witness,         'witness',         'someone who saw what happened',              '目撃者').

% --- Feelings and character --------------------------------------------
b1(e_admire,          'admire',          'to think highly of',                         '感心する').
b1(e_adorable,        'adorable',        'lovable and sweet',                          'かわいらしい').
b1(e_adore,           'adore',           'to love very much',                          '大好きだ').
b1(e_affection,       'affection',       'a warm, fond feeling',                       '愛情').
b1(e_alone,           'alone',           'without other people',                       '一人で').
b1(e_amazed,          'amazed',          'very surprised',                             '驚嘆した').
b1(e_ambition,        'ambition',        'a strong wish to succeed',                   '野心').
b1(e_ambitious,       'ambitious',       'wanting very much to succeed',               '野心的な').
b1(e_annoyed,         'annoyed',         'a little angry',                             'いらいらした').
b1(e_annoying,        'annoying',        'making you a little angry',                  'いらいらさせる').
b1(e_anxiety,         'anxiety',         'a feeling of worry',                         '不安').
b1(e_apology,         'apology',         'words saying you are sorry',                 '謝罪').
b1(e_appreciate,      'appreciate',      'to be thankful for',                         'ありがたく思う').
b1(e_ashamed,         'ashamed',         'feeling bad about what you did',             '恥じている').
b1(e_attractive,      'attractive',      'pleasing to look at',                        '魅力的な').
b1(e_aware,           'aware',           'knowing about something',                    '気づいている').
b1(e_awkward,         'awkward',         'uneasy and embarrassing',                    'ぎこちない').
b1(e_beg,             'beg',             'to ask very strongly',                       '懇願する').
b1(e_betrayal,        'betrayal',        'breaking someone\'s trust',                  '裏切り').
b1(e_charm,           'charm',           'the power to please people',                 '魅力').
b1(e_cheer,           'cheer',           'to shout to support someone',                '声援を送る').
b1(e_clumsy,          'clumsy',          'often dropping or breaking things',          '不器用な').
b1(e_comfortable,     'comfortable',     'relaxed and at ease',                        '快適な').
b1(e_compassion,      'compassion',      'feeling for others who suffer',              '思いやり').
b1(e_concerned,       'concerned',       'worried about something',                    '懸念している').
b1(e_confidence,      'confidence',      'belief in yourself',                         '自信').
b1(e_confused,        'confused',        'not able to think clearly',                  '混乱した').
b1(e_confusion,       'confusion',       'not knowing what is happening',              '混乱').
b1(e_conscience,      'conscience',      'the inner sense of right and wrong',         '良心').
b1(e_convinced,       'convinced',       'completely certain',                         '確信している').
b1(e_courage,         'courage',         'being brave',                                '勇気').
b1(e_creepy,          'creepy',          'strange and frightening',                    '気味の悪い').
b1(e_curiosity,       'curiosity',       'wanting to know things',                     '好奇心').
b1(e_delight,         'delight',         'great happiness',                            '大喜び').
b1(e_delighted,       'delighted',       'very pleased',                               '大変うれしい').
b1(e_depressed,       'depressed',       'very sad for a long time',                   '落ち込んだ').
b1(e_deserve,         'deserve',         'to have earned by your acts',                '値する').
b1(e_desire,          'desire',          'a strong wish',                              '欲望').
b1(e_despair,         'despair',         'a total loss of hope',                       '絶望').
b1(e_desperate,       'desperate',       'ready to try anything',                      '必死の').
b1(e_determined,      'determined',      'firmly decided',                             '決意の固い').
b1(e_disappoint,      'disappoint',      'to fail to meet hopes',                      '失望させる').
b1(e_disappointment,  'disappointment',  'sadness when hopes fail',                    '失望').
b1(e_embarrass,       'embarrass',       'to make feel awkward',                       '恥をかかせる').
b1(e_emotional,       'emotional',       'showing strong feelings',                    '感情的な').
b1(e_enthusiasm,      'enthusiasm',      'strong eager interest',                      '熱意').
b1(e_envy,            'envy',            'wanting what others have',                   '羨望').
b1(e_excitement,      'excitement',      'a strong happy feeling of eagerness',        '興奮').
b1(e_fascinating,     'fascinating',     'extremely interesting',                      '非常に興味深い').
b1(e_fate,            'fate',            'what must happen in your life',              '運命').
b1(e_favor,           'favor',           'a kind act you ask of someone',              '頼みごと').
b1(e_foolish,         'foolish',         'not sensible',                               '浅はかな').
b1(e_forgiveness,     'forgiveness',     'pardoning someone',                          '許し').
b1(e_frightened,      'frightened',      'full of fear',                               'おびえた').
b1(e_frightening,     'frightening',     'making you afraid',                          'ぞっとする').
b1(e_frustrated,      'frustrated',      'upset at not getting what you want',         '欲求不満の').
b1(e_furious,         'furious',         'extremely angry',                            '激怒した').
b1(e_glad,            'glad',            'happy about something',                      'うれしい').
b1(e_grief,           'grief',           'deep sadness after a loss',                  '悲嘆').
b1(e_guilt,           'guilt',           'the feeling of having done wrong',           '罪悪感').
b1(e_happiness,       'happiness',       'being happy',                                '幸福').
b1(e_humble,          'humble',          'not proud',                                  '腰の低い').
b1(e_humor,           'humor',           'being funny',                                'ユーモア').
b1(e_ignorant,        'ignorant',        'not knowing things you should',              '無知な').
b1(e_imagination,     'imagination',     'the power to picture things',                '想像力').
b1(e_impressed,       'impressed',       'full of praise for something',               '感心した').
b1(e_impression,      'impression',      'the feeling something gives you',            '印象').
b1(e_intense,         'intense',         'very strong',                                '強烈な').
b1(e_irresponsible,   'irresponsible',   'not doing what you should',                  '無責任な').
b1(e_kindness,        'kindness',        'being gentle and caring',                    '親切').
b1(e_loneliness,      'loneliness',      'the feeling of being alone',                 '孤独感').
b1(e_loyal,           'loyal',           'always on someone\'s side',                  '忠誠心のある').
b1(e_loyalty,         'loyalty',         'faithful support',                           '忠誠').
b1(e_luck,            'luck',            'good things that happen by chance',          '運').
b1(e_mad,             'mad',             'very angry',                                 '頭にきた').
b1(e_memory,          'memory',          'the power to remember',                      '記憶').
b1(e_miserable,       'miserable',       'very unhappy',                               '惨めな').
b1(e_misunderstanding, 'misunderstanding', 'a wrong idea of the meaning',                '誤解').
b1(e_modest,          'modest',          'not talking about your success',             '謙虚な').
b1(e_mysterious,      'mysterious',      'strange and hard to explain',                '謎めいた').
b1(e_naughty,         'naughty',         'badly behaved, said of a child',             'いたずらな').
b1(e_nerve,           'nerve',           'courage to do something hard',               '度胸').
b1(e_obsessed,        'obsessed',        'thinking of nothing else',                   '取りつかれた').
b1(e_obsession,       'obsession',       'a thing you cannot stop thinking of',        '執着').
b1(e_offended,        'offended',        'upset by rudeness',                          '気分を害した').
b1(e_patience,        'patience',        'calm waiting without complaint',             '忍耐').
b1(e_personality,     'personality',     'the kind of person you are',                 '人柄').
b1(e_pleasant,        'pleasant',        'nice and enjoyable',                         '心地よい').
b1(e_pleased,         'pleased',         'happy with something',                       '喜んでいる').
b1(e_pleasure,        'pleasure',        'a feeling of enjoyment',                     '楽しみ').
b1(e_pride,           'pride',           'a good feeling about what you did',          '誇り').
b1(e_rage,            'rage',            'violent anger',                              '激怒').
b1(e_reaction,        'reaction',        'what you do in reply to something',          '反応').
b1(e_reckless,        'reckless',        'not caring about danger',                    '無謀な').
b1(e_relief,          'relief',          'the good feeling when worry ends',           '安堵').
b1(e_respect,         'respect',         'a high opinion of someone',                  '尊敬').
b1(e_respectable,     'respectable',     'thought by others to be good',               'ちゃんとした').
b1(e_revenge,         'revenge',         'hurting someone who hurt you',               '復讐').
b1(e_romance,         'romance',         'a love affair',                              '恋愛').
b1(e_romantic,        'romantic',        'about love',                                 'ロマンチックな').
b1(e_satisfaction,    'satisfaction',    'the feeling of being content',               '満足感').
b1(e_scared,          'scared',          'afraid',                                     '怖がっている').
b1(e_sentimental,     'sentimental',     'full of tender feelings',                    '感傷的な').
b1(e_sigh,            'sigh',            'to breathe out long and sadly',              'ため息をつく').
b1(e_soul,            'soul',            'the part of you that lives on',              '魂').
b1(e_spirit,          'spirit',          'the part of a person that is not body',      '精神').
b1(e_stubborn,        'stubborn',        'refusing to change your mind',               '頑固な').
b1(e_suspicious,      'suspicious',      'making you think something is wrong',        '怪しい').
b1(e_sympathy,        'sympathy',        'feeling sorry for someone',                  '同情').
b1(e_temper,          'temper',          'a habit of getting angry quickly',           'かんしゃく').
b1(e_temptation,      'temptation',      'a wish to do something wrong',               '誘惑').
b1(e_terrified,       'terrified',       'extremely frightened',                       '恐怖におびえた').
b1(e_thoughtful,      'thoughtful',      'kind and caring about others',               '思いやりのある').
b1(e_thrilled,        'thrilled',        'very pleased and excited',                   '大喜びの').
b1(e_trouble,         'trouble',         'a problem or difficulty',                    'トラブル').
b1(e_uncomfortable,   'uncomfortable',   'not at ease',                                '居心地の悪い').
b1(e_unhappy,         'unhappy',         'not happy',                                  '不幸せな').
b1(e_upset,           'upset',           'unhappy and worried',                        '動揺した').
b1(e_weakness,        'weakness',        'a weak point',                               '弱点').
b1(e_willing,         'willing',         'ready and happy to do it',                   '〜する気がある').

% --- Talking and agreeing ----------------------------------------------
b1(e_accent,          'accent',          'a local way of pronouncing',                 'なまり').
b1(e_approve,         'approve',         'to say yes officially',                      '承認する').
b1(e_autograph,       'autograph',       'a famous person\'s name signed',             'サイン').
b1(e_chat,            'chat',            'to talk in a friendly way',                  'おしゃべりする').
b1(e_claim,           'claim',           'to say something is true',                   '主張する').
b1(e_communicate,     'communicate',     'to share ideas and news',                    '意思疎通する').
b1(e_communication,   'communication',   'passing on ideas and news',                  '意思疎通').
b1(e_compliment,      'compliment',      'words of praise',                            '褒め言葉').
b1(e_compromise,      'compromise',      'to agree by each giving way',                '妥協する').
b1(e_confess,         'confess',         'to admit doing wrong',                       '白状する').
b1(e_confirm,         'confirm',         'to say for sure that it is true',            '確認する').
b1(e_confront,        'confront',        'to face and challenge',                      '立ち向かう').
b1(e_congratulate,    'congratulate',    'to praise someone for success',              '祝福する').
b1(e_convince,        'convince',        'to make someone believe',                    '納得させる').
b1(e_debate,          'debate',          'a formal discussion of two sides',           '討論').
b1(e_declare,         'declare',         'to say officially',                          '宣言する').
b1(e_dialogue,        'dialogue',        'a talk between people',                      '対話').
b1(e_disturb,         'disturb',         'to bother someone',                          '邪魔をする').
b1(e_excuse,          'excuse',          'a reason given for a mistake',               '言い訳').
b1(e_explanation,     'explanation',     'reasons that make a thing clear',            '説明').
b1(e_express,         'express',         'to put feelings into words',                 '表現する').
b1(e_expression,      'expression',      'the look on a face',                         '表情').
b1(e_frankly,         'frankly',         'speaking openly',                            '率直に言って').
b1(e_gesture,         'gesture',         'a movement that shows meaning',              '身振り').
b1(e_gladly,          'gladly',          'happily, with pleasure',                     '喜んで').
b1(e_guess,           'guess',           'to say without being sure',                  '見当をつける').
b1(e_hint,            'hint',            'a small helpful clue',                       'ヒント').
b1(e_insist,          'insist',          'to say firmly and keep saying',              '言い張る').
b1(e_insult,          'insult',          'to say rude things to hurt',                 '侮辱する').
b1(e_interrupt,       'interrupt',       'to break in while someone talks',            '話をさえぎる').
b1(e_justify,         'justify',         'to give good reasons for',                   '正当化する').
b1(e_language,        'language',        'the words a people use',                     '言語').
b1(e_lie,             'lie',             'to say what is not true',                    'うそをつく').
b1(e_mean,            'mean',            'to have as a meaning',                       '意味する').
b1(e_mock,            'mock',            'to laugh at unkindly',                       'からかう').
b1(e_nickname,        'nickname',        'an informal name',                           'あだ名').
b1(e_noise,           'noise',           'unwanted loud sound',                        '騒音').
b1(e_nonsense,        'nonsense',        'words with no sense',                        'ばかげたこと').
b1(e_offend,          'offend',          'to upset by being rude',                     '気分を害する').
b1(e_persuade,        'persuade',        'to get someone to agree',                    '説得する').
b1(e_phrase,          'phrase',          'a small group of words',                     '語句').
b1(e_point,           'point',           'the main idea of what is said',              '要点').
b1(e_pretend,         'pretend',         'to act as if a thing is true',               'ふりをする').
b1(e_proposal,        'proposal',        'a written plan put forward',                 '提案書').
b1(e_propose,         'propose',         'to ask someone to marry you',                '結婚を申し込む').
b1(e_quarrel,         'quarrel',         'an angry argument',                          '口論').
b1(e_quote,           'quote',           'to repeat someone\'s exact words',           '引用する').
b1(e_recall,          'recall',          'to bring back to mind',                      '思い起こす').
b1(e_reject,          'reject',          'to say no to an offer',                      '拒絶する').
b1(e_represent,       'represent',       'to speak or act for others',                 '代表する').
b1(e_respond,         'respond',         'to give an answer',                          '応じる').
b1(e_response,        'response',        'an answer or reply',                         '応答').
b1(e_reveal,          'reveal',          'to make known',                              '明かす').
b1(e_silence,         'silence',         'no sound at all',                            '沈黙').
b1(e_sincerely,       'sincerely',       'truly, meaning what you say',                '心から').
b1(e_swear,           'swear',           'to make a serious promise',                  '誓う').
b1(e_talk,            'talk',            'to say things to someone',                   '話をする').
b1(e_urge,            'urge',            'to strongly advise',                         '強く勧める').
b1(e_yell,            'yell',            'to shout loudly',                            '怒鳴る').

% --- Nature, science and the environment -------------------------------
b1(e_acid,            'acid',            'a sour chemical that can burn',              '酸').
b1(e_air,             'air',             'what we breathe',                            '空気').
b1(e_ant,             'ant',             'a tiny insect living in groups',             'アリ').
b1(e_atmosphere,      'atmosphere',      'the mood of a place',                        '雰囲気').
b1(e_bloom,           'bloom',           'to open into flowers',                       '開花する').
b1(e_breed,           'breed',           'a type of dog, cat or farm animal',          '品種').
b1(e_breeze,          'breeze',          'a light, gentle wind',                       'そよ風').
b1(e_bubble,          'bubble',          'a ball of air in liquid',                    '泡').
b1(e_camel,           'camel',           'an animal with a hump',                      'ラクダ').
b1(e_clay,            'clay',            'soft earth used for pots',                   '粘土').
b1(e_cliff,           'cliff',           'a high steep rock face',                     '崖').
b1(e_climate,         'climate',         'the usual weather of a place',               '気候').
b1(e_coal,            'coal',            'black rock burned for heat',                 '石炭').
b1(e_coast,           'coast',           'the land next to the sea',                   '海岸').
b1(e_continent,       'continent',       'one of the great land masses',               '大陸').
b1(e_dam,             'dam',             'a wall that holds back water',               'ダム').
b1(e_deer,            'deer',            'a fast animal with antlers',                 '鹿').
b1(e_desert,          'desert',          'a dry place with little rain',               '砂漠').
b1(e_dinosaur,        'dinosaur',        'a huge animal that lived long ago',          '恐竜').
b1(e_donkey,          'donkey',          'an animal like a small horse',               'ロバ').
b1(e_dove,            'dove',            'a white bird of peace',                      'ハト').
b1(e_eagle,           'eagle',           'a large bird that hunts',                    'ワシ').
b1(e_earthquake,      'earthquake',      'a shaking of the ground',                    '地震').
b1(e_environment,     'environment',     'the natural world around us',                '環境').
b1(e_evolution,       'evolution',       'slow change of living things',               '進化').
b1(e_feather,         'feather',         'one of the soft parts on a bird',            '羽').
b1(e_fog,             'fog',             'thick cloud near the ground',                '霧').
b1(e_frost,           'frost',           'ice that forms on cold nights',              '霜').
b1(e_frozen,          'frozen',          'turned to ice',                              '凍った').
b1(e_galaxy,          'galaxy',          'a huge group of stars',                      '銀河').
b1(e_globe,           'globe',           'a round map of the world',                   '地球儀').
b1(e_goat,            'goat',            'a farm animal with horns',                   'ヤギ').
b1(e_gravity,         'gravity',         'the force that pulls things down',           '重力').
b1(e_ground,          'ground',          'the surface of the earth',                   '地面').
b1(e_harvest,         'harvest',         'the gathering of crops',                     '収穫').
b1(e_heat,            'heat',            'the hot state of weather or things',         '暑さ').
b1(e_hill,            'hill',            'a low mountain',                             '丘').
b1(e_horizon,         'horizon',         'where the sky seems to meet land',           '地平線').
b1(e_hurricane,       'hurricane',       'a violent storm with strong wind',           'ハリケーン').
b1(e_jungle,          'jungle',          'a thick tropical forest',                    'ジャングル').
b1(e_landscape,       'landscape',       'the view of an area of land',                '風景').
b1(e_leaf,            'leaf',            'a flat green part of a plant',               '葉').
b1(e_lightning,       'lightning',       'a flash of light in a storm',                '稲妻').
b1(e_lizard,          'lizard',          'a small animal with scales',                 'トカゲ').
b1(e_magic,           'magic',           'power to do impossible things',              '魔法').
b1(e_metal,           'metal',           'hard material like iron or gold',            '金属').
b1(e_miracle,         'miracle',         'a wonderful event no one can explain',       '奇跡').
b1(e_moonlight,       'moonlight',       'the light of the moon',                      '月光').
b1(e_mud,             'mud',             'wet earth',                                  '泥').
b1(e_natural,         'natural',         'made by nature',                             '自然の').
b1(e_nature,          'nature',          'the world of plants and animals',            '自然').
b1(e_nest,            'nest',            'a home a bird builds',                       '巣').
b1(e_ocean,           'ocean',           'a very large sea',                           '海洋').
b1(e_oil,             'oil',             'thick liquid for cooking or engines',        '油').
b1(e_owl,             'owl',             'a bird that hunts at night',                 'ふくろう').
b1(e_oxygen,          'oxygen',          'the gas we breathe to live',                 '酸素').
b1(e_parrot,          'parrot',          'a bright bird that copies speech',           'オウム').
b1(e_peak,            'peak',            'the pointed top of a mountain',              '頂上').
b1(e_pine,            'pine',            'a tree with needles',                        '松').
b1(e_pond,            'pond',            'a small area of still water',                '池').
b1(e_powder,          'powder',          'very small dry grains',                      '粉').
b1(e_radiation,       'radiation',       'dangerous energy from atoms',                '放射線').
b1(e_root,            'root',            'the part of a plant underground',            '根').
b1(e_rubber,          'rubber',          'a stretchy material',                        'ゴム').
b1(e_shallow,         'shallow',         'not deep',                                   '浅い').
b1(e_skeleton,        'skeleton',        'all the bones of a body',                    '骨格').
b1(e_soil,            'soil',            'the earth plants grow in',                   '土壌').
b1(e_solar,           'solar',           'of the sun',                                 '太陽の').
b1(e_spider,          'spider',          'a small creature with eight legs',           'クモ').
b1(e_squirrel,        'squirrel',        'a small animal with a bushy tail',           'リス').
b1(e_steam,           'steam',           'the gas from boiling water',                 '蒸気').
b1(e_steel,           'steel',           'a strong metal made from iron',              '鋼鉄').
b1(e_stone,           'stone',           'hard material from the ground',              '石').
b1(e_stray,           'stray',           'lost, with no home',                         '野良の').
b1(e_stream,          'stream',          'a small river',                              '小川').
b1(e_substance,       'substance',       'a kind of matter',                           '物質').
b1(e_sunlight,        'sunlight',        'the light of the sun',                       '日光').
b1(e_sunshine,        'sunshine',        'the light of the sun',                       '日差し').
b1(e_swan,            'swan',            'a large white water bird',                   '白鳥').
b1(e_temperature,     'temperature',     'how hot or cold something is',               '温度').
b1(e_tide,            'tide',            'the rise and fall of the sea',               '潮').
b1(e_turtle,          'turtle',          'an animal with a hard shell',                'カメ').
b1(e_underground,     'underground',     'below the ground',                           '地下の').
b1(e_underwater,      'underwater',      'below the surface of water',                 '水中の').
b1(e_universe,        'universe',        'all of space and the stars',                 '宇宙').
b1(e_valley,          'valley',          'low land between hills',                     '谷').
b1(e_volcano,         'volcano',         'a mountain that throws out fire',            '火山').
b1(e_wild,            'wild',            'living free in nature',                      '野生の').
b1(e_wood,            'wood',            'the hard material of trees',                 '木材').
b1(e_worm,            'worm',            'a long thin animal in soil',                 'ミミズ').

% --- Media and technology ----------------------------------------------
b1(e_actor,           'actor',           'someone who plays roles in films',           '俳優').
b1(e_album,           'album',           'a set of songs sold together',               'アルバム').
b1(e_article,         'article',         'a piece of writing in a paper',              '記事').
b1(e_astronaut,       'astronaut',       'a person who travels into space',            '宇宙飛行士').
b1(e_audience,        'audience',        'the people watching a show',                 '観客').
b1(e_audio,           'audio',           'recorded sound',                             '音声').
b1(e_author,          'author',          'a writer of books',                          '著者').
b1(e_battery,         'battery',         'a thing that stores electric power',         '電池').
b1(e_broadcast,       'broadcast',       'to send out on TV or radio',                 '放送する').
b1(e_cable,           'cable',           'a thick wire for power or signals',          'ケーブル').
b1(e_celebrity,       'celebrity',       'a famous person',                            '有名人').
b1(e_channel,         'channel',         'a TV station',                               'チャンネル').
b1(e_chapter,         'chapter',         'one part of a book',                         '章').
b1(e_chart,           'chart',           'a drawing showing information',              '図表').
b1(e_cinema,          'cinema',          'a place to watch films',                     '映画館').
b1(e_click,           'click',           'to press a mouse button',                    'クリックする').
b1(e_column,          'column',          'a regular newspaper article',                'コラム').
b1(e_comic,           'comic',           'a story told in pictures',                   '漫画').
b1(e_commercial,      'commercial',      'an ad on TV or radio',                       'コマーシャル').
b1(e_connect,         'connect',         'to join two things',                         'つなぐ').
b1(e_content,         'content',         'what a book or site holds',                  '内容').
b1(e_demonstration,   'demonstration',   'showing how something works',                '実演').
b1(e_electronic,      'electronic',      'using tiny electric parts',                  '電子の').
b1(e_entertainment,   'entertainment',   'shows and things done for fun',              '娯楽').
b1(e_episode,         'episode',         'one part of a TV series',                    '放送回').
b1(e_exhibition,      'exhibition',      'a public show of art',                       '展覧会').
b1(e_fame,            'fame',            'being known by many people',                 '名声').
b1(e_fan,             'fan',             'someone who loves a team or star',           'ファン').
b1(e_fashion,         'fashion',         'the style of clothes now popular',           'ファッション').
b1(e_fiction,         'fiction',         'stories that are made up',                   'フィクション').
b1(e_horror,          'horror',          'a kind of story meant to scare',             'ホラー').
b1(e_image,           'image',           'a picture on a screen or page',              '画像').
b1(e_information,     'information',     'facts about something',                      '情報').
b1(e_internet,        'internet',        'the network that links computers',           'インターネット').
b1(e_journalist,      'journalist',      'someone who writes news reports',            '記者').
b1(e_legendary,       'legendary',       'very famous for a long time',                '伝説的な').
b1(e_lyrics,          'lyrics',          'the words of a song',                        '歌詞').
b1(e_media,           'media',           'TV, papers and the internet',                'メディア').
b1(e_microphone,      'microphone',      'a device that picks up sound',               'マイク').
b1(e_movie,           'movie',           'a story shown on a screen',                  '映画').
b1(e_network,         'network',         'a system of linked things',                  'ネットワーク').
b1(e_novel,           'novel',           'a long written story',                       '小説').
b1(e_orchestra,       'orchestra',       'a large group playing music',                'オーケストラ').
b1(e_plot,            'plot',            'the events of a story',                      'あらすじ').
b1(e_poem,            'poem',            'a piece of writing in lines',                '詩').
b1(e_poet,            'poet',            'someone who writes poems',                   '詩人').
b1(e_poetry,          'poetry',          'poems as a form of art',                     '詩歌').
b1(e_post,            'post',            'to put a message online',                    '投稿する').
b1(e_poster,          'poster',          'a large printed picture or notice',          'ポスター').
b1(e_profile,         'profile',         'a short account of a person',                'プロフィール').
b1(e_program,         'program',         'a show on TV or radio',                      '番組').
b1(e_recording,       'recording',       'sound or pictures that are stored',          '録音').
b1(e_satellite,       'satellite',       'a machine that circles the Earth',           '人工衛星').
b1(e_scandal,         'scandal',         'a shocking public wrong',                    'スキャンダル').
b1(e_scene,           'scene',           'one part of a play or film',                 '場面').
b1(e_screen,          'screen',          'the flat display of a device',               '画面').
b1(e_script,          'script',          'the written words of a play or film',        '台本').
b1(e_speech,          'speech',          'a formal talk to people',                    '演説').
b1(e_style,           'style',           'a way of doing or looking',                  '様式').
b1(e_technology,      'technology',      'science used in machines',                   '科学技術').
b1(e_text,            'text',            'written words',                              '文章').
b1(e_trailer,         'trailer',         'a short ad for a film',                      '予告編').
b1(e_version,         'version',         'one form of something',                      'バージョン').
b1(e_video,           'video',           'recorded moving pictures',                   '動画').
b1(e_violin,          'violin',          'a string instrument held at the chin',       'バイオリン').
b1(e_volume,          'volume',          'how loud a sound is',                        '音量').
b1(e_website,         'website',         'a set of pages on the internet',             'ウェブサイト').

% --- Free time, sport and the arts -------------------------------------
b1(e_adventure,       'adventure',       'an exciting, risky experience',              '冒険').
b1(e_amateur,         'amateur',         'someone not paid for a sport',               'アマチュア').
b1(e_audition,        'audition',        'a test performance for a part',              'オーディション').
b1(e_award,           'award',           'a prize given for good work',                '表彰').
b1(e_barbecue,        'barbecue',        'cooking food outside over fire',             'バーベキュー').
b1(e_baseball,        'baseball',        'a bat-and-ball game',                        '野球').
b1(e_beauty,          'beauty',          'being beautiful',                            '美しさ').
b1(e_bench,           'bench',           'a long seat for several people',             'ベンチ').
b1(e_bowling,         'bowling',         'rolling a ball at pins',                     'ボウリング').
b1(e_cafe,            'cafe',            'a small place for coffee',                   '喫茶店').
b1(e_camping,         'camping',         'staying in a tent outdoors',                 'キャンプ').
b1(e_celebrate,       'celebrate',       'to mark a happy day',                        '祝う').
b1(e_celebration,     'celebration',     'a happy event for something good',           'お祝い').
b1(e_champion,        'champion',        'the winner of a contest',                    '優勝者').
b1(e_championship,    'championship',    'a contest to find the best',                 '選手権').
b1(e_chess,           'chess',           'a board game with kings and queens',         'チェス').
b1(e_choir,           'choir',           'a group that sings together',                '合唱団').
b1(e_circus,          'circus',          'a show with acrobats and clowns',            'サーカス').
b1(e_climb,           'climb',           'to go up using hands and feet',              '登る').
b1(e_concert,         'concert',         'a live music show',                          'コンサート').
b1(e_contest,         'contest',         'a match to find the best',                   'コンテスト').
b1(e_dive,            'dive',            'to jump head first into water',              '飛び込む').
b1(e_fantasy,         'fantasy',         'something imagined, not real',               '空想').
b1(e_festival,        'festival',        'a time of public celebration',               '祭り').
b1(e_fireworks,       'fireworks',       'bright explosions in the night sky',         '花火').
b1(e_fountain,        'fountain',        'water shot into the air',                    '噴水').
b1(e_fun,             'fun',             'something that you enjoy',                   '楽しいこと').
b1(e_gallery,         'gallery',         'a place that shows art',                     '画廊').
b1(e_genius,          'genius',          'someone extremely clever',                   '天才').
b1(e_golf,            'golf',            'a game of hitting a ball into holes',        'ゴルフ').
b1(e_gym,             'gym',             'a place for exercise',                       'ジム').
b1(e_hike,            'hike',            'to walk a long way in the hills',            'ハイキングする').
b1(e_hobby,           'hobby',           'something you do for fun',                   '趣味').
b1(e_hockey,          'hockey',          'a game with sticks and a puck',              'ホッケー').
b1(e_honeymoon,       'honeymoon',       'a holiday after a wedding',                  '新婚旅行').
b1(e_hunt,            'hunt',            'to chase animals to kill them',              '狩る').
b1(e_instrument,      'instrument',      'something used to make music',               '楽器').
b1(e_jazz,            'jazz',            'a kind of music with free rhythm',           'ジャズ').
b1(e_karate,          'karate',          'a Japanese fighting sport',                  '空手').
b1(e_league,          'league',          'a group of teams playing each other',        'リーグ').
b1(e_massage,         'massage',         'rubbing the body to relax',                  'マッサージ').
b1(e_match,           'match',           'a game between two sides',                   '試合').
b1(e_medal,           'medal',           'a metal prize for winning',                  'メダル').
b1(e_melody,          'melody',          'a tune',                                     'メロディー').
b1(e_nap,             'nap',             'a short sleep in the day',                   '昼寝').
b1(e_opera,           'opera',           'a play in which words are sung',             'オペラ').
b1(e_opponent,        'opponent',        'the one you play against',                   '対戦相手').
b1(e_parade,          'parade',          'people marching in a show',                  'パレード').
b1(e_paradise,        'paradise',        'a perfect, happy place',                     '楽園').
b1(e_photography,     'photography',     'the art of taking pictures',                 '写真撮影').
b1(e_picnic,          'picnic',          'a meal eaten outdoors',                      'ピクニック').
b1(e_portrait,        'portrait',        'a picture of a person',                      '肖像画').
b1(e_prank,           'prank',           'a playful trick',                            'いたずら').
b1(e_puzzle,          'puzzle',          'a game to solve',                            'パズル').
b1(e_race,            'race',            'a contest of speed',                         '競走').
b1(e_racket,          'racket',          'a bat with strings, as in tennis',           'ラケット').
b1(e_rehearsal,       'rehearsal',       'a practice before a show',                   'リハーサル').
b1(e_score,           'score',           'to win a point in a game',                   '得点する').
b1(e_sight,           'sight',           'something you see',                          '光景').
b1(e_sketch,          'sketch',          'a quick rough drawing',                      'スケッチ').
b1(e_soccer,          'soccer',          'a ball game played with the feet',           'サッカー').
b1(e_stadium,         'stadium',         'a large sports ground with seats',           '競技場').
b1(e_tattoo,          'tattoo',          'a picture marked on the skin',               '入れ墨').
b1(e_tournament,      'tournament',      'a series of games to find a winner',         'トーナメント').
b1(e_trophy,          'trophy',          'a cup given as a prize',                     'トロフィー').
b1(e_tune,            'tune',            'a melody',                                   '曲').
b1(e_view,            'view',            'what you can see from a place',              '眺め').
b1(e_wrestling,       'wrestling',       'a sport of holding and throwing',            'レスリング').
b1(e_yoga,            'yoga',            'exercise with stretching and breath',        'ヨガ').

% --- Ideas, reasons and situations -------------------------------------
b1(e_action,          'action',          'something that is done',                     '行為').
b1(e_activity,        'activity',        'something people do',                        '活動').
b1(e_addition,        'addition',        'something that is added',                    '追加').
b1(e_advantage,       'advantage',       'something that helps you win',               '利点').
b1(e_aid,             'aid',             'help, often money or food',                  '援助').
b1(e_alternative,     'alternative',     'another possible choice',                    '代案').
b1(e_aspect,          'aspect',          'one side of a matter',                       '一面').
b1(e_background,      'background',      'what is behind; a person\'s past',           '背景').
b1(e_balance,         'balance',         'a state where things are even',              'バランス').
b1(e_basis,           'basis',           'the reason behind something',                '根拠').
b1(e_benefit,         'benefit',         'a good result or advantage',                 '恩恵').
b1(e_burden,          'burden',          'a heavy load or duty',                       '重荷').
b1(e_capacity,        'capacity',        'how much something can hold',                '容量').
b1(e_caution,         'caution',         'care to avoid danger',                       '用心').
b1(e_century,         'century',         'a hundred years',                            '世紀').
b1(e_chance,          'chance',          'how likely something is',                    '見込み').
b1(e_choice,          'choice',          'picking one from many',                      '選択').
b1(e_circle,          'circle',          'a round shape',                              '円').
b1(e_clue,            'clue',            'a sign that helps solve something',          '手がかり').
b1(e_combination,     'combination',     'things put together',                        '組み合わせ').
b1(e_concept,         'concept',         'a general idea',                             '概念').
b1(e_concern,         'concern',         'a worry about something',                    '懸念').
b1(e_conclusion,      'conclusion',      'a decision reached at the end',              '結論').
b1(e_condition,       'condition',       'the state something is in',                  '状態').
b1(e_connection,      'connection',      'a link between things',                      'つながり').
b1(e_consideration,   'consideration',   'careful thought',                            '考慮').
b1(e_core,            'core',            'the central part',                           '核心').
b1(e_cycle,           'cycle',           'events that repeat in order',                '周期').
b1(e_damage,          'damage',          'harm done to a thing',                       '損害').
b1(e_danger,          'danger',          'the chance of harm',                         '危険').
b1(e_decision,        'decision',        'a choice made after thinking',               '決定').
b1(e_depth,           'depth',           'how deep something is',                      '深さ').
b1(e_difference,      'difference',      'the way things are not alike',               '違い').
b1(e_distraction,     'distraction',     'something that takes your mind away',        '気が散るもの').
b1(e_effect,          'effect',          'a change caused by something',               '効果').
b1(e_element,         'element',         'a basic part of a whole',                    '要素').
b1(e_end,             'end',             'the last part',                              '終わり').
b1(e_ending,          'ending',          'the way something finishes',                 '終わり方').
b1(e_energy,          'energy',          'the power to work or move',                  'エネルギー').
b1(e_era,             'era',             'a long period of history',                   '時代').
b1(e_essence,         'essence',         'the most basic part',                        '本質').
b1(e_exception,       'exception',       'one that does not follow the rule',          '例外').
b1(e_extent,          'extent',          'how far or how much',                        '程度').
b1(e_faith,           'faith',           'belief in God',                              '信仰').
b1(e_feature,         'feature',         'an important part or quality',               '特徴').
b1(e_foundation,      'foundation',      'the base something rests on',                '基礎').
b1(e_frequency,       'frequency',       'how often something happens',                '頻度').
b1(e_function,        'function',        'the purpose something serves',               '機能').
b1(e_future,          'future',          'the time still to come',                     '将来').
b1(e_gap,             'gap',             'an empty space between',                     '隙間').
b1(e_harm,            'harm',            'hurt or injury',                             '害').
b1(e_harmony,         'harmony',         'peaceful agreement',                         '調和').
b1(e_idea,            'idea',            'a thought or plan',                          'アイデア').
b1(e_illusion,        'illusion',        'a false idea or image',                      '幻想').
b1(e_impact,          'impact',          'a strong effect',                            '衝撃').
b1(e_importance,      'importance',      'how much something matters',                 '重要性').
b1(e_influence,       'influence',       'power to change others',                     '影響').
b1(e_inspiration,     'inspiration',     'a sudden good idea',                         'ひらめき').
b1(e_instance,        'instance',        'one case of something',                      '事例').
b1(e_instinct,        'instinct',        'a natural urge you are born with',           '本能').
b1(e_integrity,       'integrity',       'being honest and having morals',             '高潔さ').
b1(e_intelligence,    'intelligence',    'the ability to learn and think',             '知能').
b1(e_intent,          'intent',          'what you mean to do',                        '意図').
b1(e_intention,       'intention',       'what you plan to do',                        'つもり').
b1(e_invention,       'invention',       'something made for the first time',          '発明').
b1(e_involvement,     'involvement',     'taking part in something',                   '関与').
b1(e_issue,           'issue',           'an important topic people discuss',          '課題').
b1(e_length,          'length',          'how long something is',                      '長さ').
b1(e_lifestyle,       'lifestyle',       'the way a person lives',                     '生活様式').
b1(e_lifetime,        'lifetime',        'the whole length of a life',                 '生涯').
b1(e_limit,           'limit',           'the furthest point allowed',                 '限度').
b1(e_logic,           'logic',           'clear, careful reasoning',                   '論理').
b1(e_matter,          'matter',          'a subject or situation',                     '事柄').
b1(e_maximum,         'maximum',         'the largest amount possible',                '最大').
b1(e_mechanism,       'mechanism',       'the way something works',                    '機構').
b1(e_minimum,         'minimum',         'the smallest amount possible',               '最小限').
b1(e_moment,          'moment',          'a very short time',                          '瞬間').
b1(e_motive,          'motive',          'a reason for doing something',               '動機').
b1(e_mystery,         'mystery',         'something no one can explain',               '謎').
b1(e_myth,            'myth',            'an old story or a false belief',             '神話').
b1(e_object,          'object',          'a thing you can see or touch',               '物体').
b1(e_occasion,        'occasion',        'a particular time or event',                 '折').
b1(e_option,          'option',          'one of the choices',                         '選択肢').
b1(e_origin,          'origin',          'where something began',                      '起源').
b1(e_outcome,         'outcome',         'how something ends',                         '結末').
b1(e_pattern,         'pattern',         'a repeated design or way',                   'パターン').
b1(e_perfection,      'perfection',      'being without faults',                       '完璧さ').
b1(e_period,          'period',          'a length of time',                           '期間').
b1(e_perspective,     'perspective',     'a way of seeing things',                     '観点').
b1(e_phase,           'phase',           'one stage of a process',                     '局面').
b1(e_phenomenon,      'phenomenon',      'something that happens or exists',           '現象').
b1(e_philosophy,      'philosophy',      'the study of thought and truth',             '哲学').
b1(e_piece,           'piece',           'a part broken or cut off',                   'かけら').
b1(e_position,        'position',        'where something is',                         '位置').
b1(e_possibility,     'possibility',     'something that might happen',                '可能性').
b1(e_power,           'power',           'the ability to control others',              '権力').
b1(e_principle,       'principle',       'a basic rule or belief',                     '原則').
b1(e_priority,        'priority',        'the thing that comes first',                 '優先事項').
b1(e_purpose,         'purpose',         'the reason for doing something',             '目的').
b1(e_reality,         'reality',         'what is really true',                        '現実').
b1(e_responsibility,  'responsibility',  'a duty to look after something',             '責任').
b1(e_sacrifice,       'sacrifice',       'giving up something for others',             '犠牲').
b1(e_scenario,        'scenario',        'a possible series of events',                '筋書き').
b1(e_self,            'self',            'who you are',                                '自己').
b1(e_sequence,        'sequence',        'the order things come in',                   '順序').
b1(e_situation,       'situation',       'what is happening at a time',                '状況').
b1(e_size,            'size',            'how big something is',                       '大きさ').
b1(e_structure,       'structure',       'the way parts are put together',             '構造').
b1(e_struggle,        'struggle',        'a long hard effort',                         '苦労').
b1(e_surface,         'surface',         'the outside top layer',                      '表面').
b1(e_suspicion,       'suspicion',       'a feeling someone did wrong',                '疑惑').
b1(e_symbol,          'symbol',          'a sign that stands for something',           '象徴').
b1(e_system,          'system',          'a set of parts working together',            '仕組み').
b1(e_type,            'type',            'a kind of thing',                            '種類').
b1(e_variety,         'variety',         'many different kinds',                       '多様性').
b1(e_wisdom,          'wisdom',          'good sense from experience',                 '知恵').

% --- Doing: action and change ------------------------------------------
b1(e_abandon,         'abandon',         'to leave behind for good',                   '見捨てる').
b1(e_accompany,       'accompany',       'to go along with',                           '同行する').
b1(e_accomplish,      'accomplish',      'to succeed in doing',                        '成し遂げる').
b1(e_act,             'act',             'to do something, to take action',            '行動する').
b1(e_activate,        'activate',        'to make a machine start',                    '起動する').
b1(e_add,             'add',             'to put with something else',                 '加える').
b1(e_adjust,          'adjust',          'to change a little to fit',                  '調整する').
b1(e_adopt,           'adopt',           'to take a child as your own',                '養子にする').
b1(e_affect,          'affect',          'to make a change in',                        '影響を与える').
b1(e_aim,             'aim',             'to try to reach a goal',                     '目指す').
b1(e_associate,       'associate',       'to link in the mind',                        '連想する').
b1(e_assume,          'assume',          'to think true without proof',                '想定する').
b1(e_attract,         'attract',         'to pull toward',                             '引きつける').
b1(e_bark,            'bark',            'to make a dog\'s loud sound',                '吠える').
b1(e_beat,            'beat',            'to win against',                             '打ち負かす').
b1(e_behave,          'behave',          'to act in a certain way',                    '振る舞う').
b1(e_blink,           'blink',           'to shut and open your eyes fast',            'まばたきする').
b1(e_blow,            'blow',            'to push air out of the mouth',               '吹く').
b1(e_bother,          'bother',          'to disturb or annoy',                        '邪魔する').
b1(e_bounce,          'bounce',          'to spring back after hitting',               '跳ね返る').
b1(e_chase,           'chase',           'to run after',                               '追いかける').
b1(e_cheat,           'cheat',           'to break rules to win',                      'ずるをする').
b1(e_check,           'check',           'to make sure a thing is right',              '点検する').
b1(e_chop,            'chop',            'to cut into pieces',                         '切り刻む').
b1(e_clap,            'clap',            'to hit your hands together',                 '拍手する').
b1(e_collapse,        'collapse',        'to fall down suddenly',                      '崩壊する').
b1(e_cooperate,       'cooperate',       'to work together',                           '協力する').
b1(e_cope,            'cope',            'to deal with something hard',                '対処する').
b1(e_cover,           'cover',           'to put a thing over',                        '覆う').
b1(e_detect,          'detect',          'to notice or find',                          '感知する').
b1(e_display,         'display',         'to show for people to see',                  '陳列する').
b1(e_dodge,           'dodge',           'to move quickly out of the way',             'よける').
b1(e_eliminate,       'eliminate',       'to remove completely',                       '排除する').
b1(e_embrace,         'embrace',         'to hold someone in your arms',               '抱きしめる').
b1(e_encounter,       'encounter',       'to meet by chance',                          '遭遇する').
b1(e_endure,          'endure',          'to suffer something for long',               '耐え忍ぶ').
b1(e_ensure,          'ensure',          'to make certain',                            '確実にする').
b1(e_erase,           'erase',           'to remove writing or data',                  '消去する').
b1(e_exhibit,         'exhibit',         'to show in public',                          '展示する').
b1(e_expand,          'expand',          'to grow larger',                             '拡大する').
b1(e_explore,         'explore',         'to travel through to learn',                 '探検する').
b1(e_expose,          'expose',          'to make a secret known',                     '暴露する').
b1(e_extend,          'extend',          'to make longer',                             '延ばす').
b1(e_fade,            'fade',            'to lose color slowly',                       '色あせる').
b1(e_feed,            'feed',            'to give food to',                            '食べさせる').
b1(e_fetch,           'fetch',           'to go and bring back',                       '取ってくる').
b1(e_fight,           'fight',           'to use force against',                       '戦う').
b1(e_frighten,        'frighten',        'to make afraid',                             '怖がらせる').
b1(e_fulfill,         'fulfill',         'to carry out a promise or duty',             '果たす').
b1(e_grab,            'grab',            'to take hold of quickly',                    'つかむ').
b1(e_grip,            'grip',            'to hold very tightly',                       '握る').
b1(e_halt,            'halt',            'to come to a stop',                          '停止する').
b1(e_hesitate,        'hesitate',        'to pause before acting',                     'ためらう').
b1(e_ignore,          'ignore',          'to pay no attention to',                     '無視する').
b1(e_imagine,         'imagine',         'to make a picture in the mind',              '想像する').
b1(e_impress,         'impress',         'to make people think well of you',           '好印象を与える').
b1(e_indicate,        'indicate',        'to point to or show',                        '指し示す').
b1(e_interfere,       'interfere',       'to get involved without being asked',        '干渉する').
b1(e_invent,          'invent',          'to make something new for the first time',   '発明する').
b1(e_investigate,     'investigate',     'to look into carefully',                     '調査する').
b1(e_involve,         'involve',         'to have as a necessary part',                '伴う').
b1(e_lean,            'lean',            'to rest against something',                  '寄りかかる').
b1(e_load,            'load',            'to put goods onto a vehicle',                '積む').
b1(e_locate,          'locate',          'to find where something is',                 '突き止める').
b1(e_mix,             'mix',             'to put things together and stir',            '混ぜる').
b1(e_obey,            'obey',            'to do what you are told',                    '服従する').
b1(e_observe,         'observe',         'to watch carefully',                         '観察する').
b1(e_occur,           'occur',           'to take place',                              '発生する').
b1(e_organize,        'organize',        'to plan and arrange an event',               '企画する').
b1(e_overcome,        'overcome',        'to beat a difficulty',                       '克服する').
b1(e_participate,     'participate',     'to take part',                               '参加する').
b1(e_pin,             'pin',             'to fasten with a sharp metal point',         'ピンで留める').
b1(e_predict,         'predict',         'to say what will happen',                    '予測する').
b1(e_preserve,        'preserve',        'to keep from harm or decay',                 '保存する').
b1(e_proceed,         'proceed',         'to go on with something',                    '続行する').
b1(e_publish,         'publish',         'to print a book for sale',                   '出版する').
b1(e_pursue,          'pursue',          'to follow and try to reach',                 '追求する').
b1(e_reach,           'reach',           'to get as far as',                           '到達する').
b1(e_react,           'react',           'to act in answer to something',              '反応する').
b1(e_reconsider,      'reconsider',      'to think again about',                       '考え直す').
b1(e_refer,           'refer',           'to look at for information',                 '参照する').
b1(e_reflect,         'reflect',         'to show an image, as a mirror does',         '映す').
b1(e_regard,          'regard',          'to think of in a certain way',               'みなす').
b1(e_relate,          'relate',          'to connect in thought',                      '関連づける').
b1(e_release,         'release',         'to set free',                                '解放する').
b1(e_rely,            'rely',            'to depend on',                               '頼る').
b1(e_remain,          'remain',          'to stay after others go',                    '残る').
b1(e_reserve,         'reserve',         'to keep for later',                          '取っておく').
b1(e_resolve,         'resolve',         'to settle a problem',                        '解消する').
b1(e_retrieve,        'retrieve',        'to get back',                                '取り戻す').
b1(e_reverse,         'reverse',         'to turn the other way',                      '逆にする').
b1(e_rot,             'rot',             'to go bad and decay',                        '腐る').
b1(e_ruin,            'ruin',            'to spoil completely',                        '台無しにする').
b1(e_rush,            'rush',            'to go somewhere very fast',                  '急いで行く').
b1(e_satisfy,         'satisfy',         'to give what is wanted',                     '満足させる').
b1(e_scratch,         'scratch',         'to rub with nails or claws',                 'ひっかく').
b1(e_ski,             'ski',             'to slide on snow on long boards',            'スキーをする').
b1(e_slap,            'slap',            'to hit with an open hand',                   '平手打ちする').
b1(e_slide,           'slide',           'to move smoothly over a surface',            '滑る').
b1(e_slip,            'slip',            'to slide by accident',                       '足を滑らせる').
b1(e_smash,           'smash',           'to break into pieces violently',             '粉々にする').
b1(e_spill,           'spill',           'to let liquid fall out',                     'こぼす').
b1(e_spin,            'spin',            'to turn round fast',                         'くるくる回る').
b1(e_splash,          'splash',          'to throw drops of water',                    'はねかける').
b1(e_split,           'split',           'to break into parts',                        '割る').
b1(e_spoil,           'spoil',           'to give a child too much',                   '甘やかす').
b1(e_spray,           'spray',           'to send out liquid in drops',                '吹きかける').
b1(e_squeeze,         'squeeze',         'to press hard together',                     '絞る').
b1(e_stick,           'stick',           'to fix with glue',                           'くっつける').
b1(e_substitute,      'substitute',      'to use in place of another',                 '代用する').
b1(e_swap,            'swap',            'to give and get in return',                  '取り替える').
b1(e_tolerate,        'tolerate',        'to accept something you dislike',            '容認する').
b1(e_transform,       'transform',       'to change completely',                       '一変させる').
b1(e_twist,           'twist',           'to turn while bending',                      'ねじる').
b1(e_underestimate,   'underestimate',   'to think too little of',                     '過小評価する').
b1(e_undo,            'undo',            'to reverse what was done',                   '元に戻す').
b1(e_unlock,          'unlock',          'to open with a key',                         '鍵を開ける').
b1(e_update,          'update',          'to make more current',                       '更新する').
b1(e_vanish,          'vanish',          'to disappear suddenly',                      '姿を消す').
b1(e_wander,          'wander',          'to walk with no aim',                        'さまよう').
b1(e_weep,            'weep',            'to cry with tears',                          '涙を流す').

% --- Describing --------------------------------------------------------
b1(e_absolute,        'absolute',        'complete, total',                            '絶対的な').
b1(e_absolutely,      'absolutely',      'completely',                                 '絶対に').
b1(e_absurd,          'absurd',          'silly and unreasonable',                     'ばかげた').
b1(e_accurate,        'accurate',        'exact and without errors',                   '的確な').
b1(e_active,          'active',          'busy doing things',                          '活発な').
b1(e_actual,          'actual',          'real, existing in fact',                     '実際の').
b1(e_actually,        'actually',        'in fact',                                    '実は').
b1(e_additional,      'additional',      'added, extra',                               '追加の').
b1(e_advanced,        'advanced',        'at a high level',                            '上級の').
b1(e_afterwards,      'afterwards',      'at a later time',                            'その後').
b1(e_aggressive,      'aggressive',      'ready to attack or fight',                   '攻撃的な').
b1(e_ago,             'ago',             'back in time from now',                      '〜前に').
b1(e_already,         'already',         'before now',                                 'すでに').
b1(e_altogether,      'altogether',      'in total',                                   '全部で').
b1(e_amazing,         'amazing',         'very surprising',                            '驚くべき').
b1(e_amusing,         'amusing',         'making you smile',                           '笑える').
b1(e_annual,          'annual',          'happening once a year',                      '年に一度の').
b1(e_anonymous,       'anonymous',       'with name unknown',                          '匿名の').
b1(e_anymore,         'anymore',         'any longer',                                 'もはや').
b1(e_anytime,         'anytime',         'at whatever time',                           'いつでも').
b1(e_anyway,          'anyway',          'in any case',                                'とにかく').
b1(e_apart,           'apart',           'separated by space',                         '離れて').
b1(e_apparently,      'apparently',      'it seems that',                              'どうやら').
b1(e_appropriate,     'appropriate',     'right for the situation',                    'ふさわしい').
b1(e_approximately,   'approximately',   'roughly, about',                             'およそ').
b1(e_arrogant,        'arrogant',        'too proud of yourself',                      '傲慢な').
b1(e_artificial,      'artificial',      'made by people, not natural',                '人工の').
b1(e_artistic,        'artistic',        'good at art',                                '芸術的な').
b1(e_authentic,       'authentic',       'real, not a copy',                           '正真正銘の').
b1(e_automatic,       'automatic',       'working by itself',                          '自動の').
b1(e_average,         'average',         'usual, typical in amount',                   '平均的な').
b1(e_bald,            'bald',            'having no hair on the head',                 'はげた').
b1(e_bare,            'bare',            'with no covering',                           'むき出しの').
b1(e_barely,          'barely',          'only just',                                  'かろうじて').
b1(e_basic,           'basic',           'simple and most needed',                     '基本的な').
b1(e_basically,       'basically',       'in the most important ways',                 '基本的に').
b1(e_biological,      'biological',      'about living things',                        '生物学的な').
b1(e_bizarre,         'bizarre',         'very odd',                                   '異様な').
b1(e_blank,           'blank',           'with nothing written on it',                 '空白の').
b1(e_blond,           'blond',           'having pale yellow hair',                    '金髪の').
b1(e_boring,          'boring',          'not interesting',                            'つまらない').
b1(e_brief,           'brief',           'lasting a short time',                       '手短な').
b1(e_brilliant,       'brilliant',       'very clever or very good',                   '見事な').
b1(e_broad,           'broad',           'wide',                                       '幅の広い').
b1(e_broken,          'broken',          'damaged and not working',                    '壊れた').
b1(e_brutal,          'brutal',          'very cruel and violent',                     '残忍な').
b1(e_capable,         'capable',         'able to do things well',                     '有能な').
b1(e_casual,          'casual',          'relaxed, not formal',                        '気楽な').
b1(e_central,         'central',         'in the middle',                              '中央の').
b1(e_challenging,     'challenging',     'hard but interesting',                       'やりがいのある').
b1(e_charming,        'charming',        'pleasant and attractive',                    '愛嬌のある').
b1(e_clear,           'clear',           'easy to understand',                         '明らかな').
b1(e_clearly,         'clearly',         'in a way easy to see',                       '明らかに').
b1(e_connected,       'connected',       'joined together',                            'つながった').
b1(e_conscious,       'conscious',       'awake and aware',                            '意識のある').
b1(e_consistent,      'consistent',      'always the same',                            '一貫した').
b1(e_constant,        'constant',        'never stopping',                             '絶え間ない').
b1(e_constantly,      'constantly',      'all the time',                               '絶えず').
b1(e_convenient,      'convenient',      'easy and useful for you',                    '便利な').
b1(e_critical,        'critical',        'very serious and dangerous',                 '危機的な').
b1(e_crucial,         'crucial',         'extremely important',                        '決定的な').
b1(e_cultural,        'cultural',        'about art and customs',                      '文化的な').
b1(e_currently,       'currently',       'at present',                                 '現在').
b1(e_deadly,          'deadly',          'able to kill',                               '命にかかわる').
b1(e_decent,          'decent',          'good enough, acceptable',                    'まともな').
b1(e_dedicated,       'dedicated',       'giving time and effort to a cause',          '献身的な').
b1(e_definite,        'definite',        'clear and certain',                          '明確な').
b1(e_definitely,      'definitely',      'without any doubt',                          '間違いなく').
b1(e_deliberately,    'deliberately',    'on purpose',                                 'わざと').
b1(e_delightful,      'delightful',      'very pleasing',                              '愉快な').
b1(e_depressing,      'depressing',      'making you feel sad',                        '気が滅入る').
b1(e_deserted,        'deserted',        'empty of people',                            '人けのない').
b1(e_desperately,     'desperately',     'with great need',                            '必死に').
b1(e_devoted,         'devoted',         'loving and loyal',                           '愛情深い').
b1(e_digital,         'digital',         'using computer numbers',                     'デジタルの').
b1(e_directly,        'directly',        'with nothing between',                       '直接').
b1(e_disgusting,      'disgusting',      'very unpleasant to see or taste',            '気持ち悪い').
b1(e_domestic,        'domestic',        'inside one country',                         '国内の').
b1(e_dramatic,        'dramatic',        'sudden and striking',                        '劇的な').
b1(e_dreadful,        'dreadful',        'very bad or unpleasant',                     '悲惨な').
b1(e_dull,            'dull',            'not interesting',                            '退屈な').
b1(e_eager,           'eager',           'wanting very much to do',                    '熱心な').
b1(e_effective,       'effective',       'working well',                               '効果的な').
b1(e_elaborate,       'elaborate',       'detailed and complicated',                   '手の込んだ').
b1(e_electric,        'electric',        'worked by electricity',                      '電動の').
b1(e_electrical,      'electrical',      'using or about electric power',              '電気の').
b1(e_elegant,         'elegant',         'graceful and stylish',                       '優雅な').
b1(e_elsewhere,       'elsewhere',       'in another place',                           'ほかの場所で').
b1(e_embarrassing,    'embarrassing',    'making you feel awkward',                    '気まずい').
b1(e_emotionally,     'emotionally',     'in terms of feelings',                       '感情的に').
b1(e_endless,         'endless',         'never stopping',                             '果てしない').
b1(e_engaged,         'engaged',         'having promised to marry',                   '婚約している').
b1(e_enormous,        'enormous',        'very big',                                   '莫大な').
b1(e_entire,          'entire',          'whole, all of it',                           '全部の').
b1(e_entirely,        'entirely',        'wholly',                                     '全面的に').
b1(e_especially,      'especially',      'more than others',                           '特に').
b1(e_essential,       'essential',       'completely necessary',                       '不可欠な').
b1(e_essentially,     'essentially',     'basically',                                  '本質的に').
b1(e_eternal,         'eternal',         'lasting for ever',                           '永遠の').
b1(e_eventually,      'eventually',      'in the end, after a long time',              '最終的に').
b1(e_ever,            'ever',            'at any time',                                'これまでに').
b1(e_everyday,        'everyday',        'happening every day',                        '日常の').
b1(e_evil,            'evil',            'very bad and cruel',                         '邪悪な').
b1(e_exact,           'exact',           'correct in every detail',                    '正確な').
b1(e_exactly,         'exactly',         'just so, no more or less',                   'まさに').
b1(e_excellent,       'excellent',       'very good',                                  '優れた').
b1(e_exclusive,       'exclusive',       'only for one person or group',               '独占的な').
b1(e_exotic,          'exotic',          'from a far foreign land',                    '異国風の').
b1(e_extraordinary,   'extraordinary',   'very unusual',                               '並外れた').
b1(e_extreme,         'extreme',         'very great, beyond normal',                  '極端な').
b1(e_extremely,       'extremely',       'very, very',                                 '極めて').
b1(e_faithful,        'faithful',        'loyal and true',                             '忠実な').
b1(e_false,           'false',           'not true',                                   '誤った').
b1(e_fantastic,       'fantastic',       'extremely good',                             '最高の').
b1(e_fatal,           'fatal',           'causing death',                              '致命的な').
b1(e_fierce,          'fierce',          'wild and strong',                            '激しい').
b1(e_final,           'final',           'coming at the end',                          '最終の').
b1(e_fine,            'fine',            'well, all right',                            '大丈夫な').
b1(e_fortunate,       'fortunate',       'lucky',                                      '恵まれた').
b1(e_fortunately,     'fortunately',     'by good luck',                               '幸いにも').
b1(e_fragile,         'fragile',         'easily broken',                              '壊れやすい').
b1(e_free,            'free',            'costing nothing',                            '無料の').
b1(e_freely,          'freely',          'without limits',                             '自由に').
b1(e_fundamental,     'fundamental',     'basic and important',                        '根本的な').
b1(e_generally,       'generally',       'in most cases',                              '一般に').
b1(e_genuine,         'genuine',         'real, not fake',                             '偽りのない').
b1(e_great,           'great',           'very large or important',                    '偉大な').
b1(e_greatly,         'greatly',         'very much',                                  '大いに').
b1(e_greedy,          'greedy',          'wanting more than you need',                 '欲張りな').
b1(e_hard,            'hard',            'not soft',                                   '硬い').
b1(e_harmless,        'harmless',        'not able to hurt',                           '無害な').
b1(e_harsh,           'harsh',           'cruel and severe',                           '過酷な').
b1(e_historical,      'historical',      'about the past',                             '歴史上の').
b1(e_horrible,        'horrible',        'causing fear or disgust',                    '恐ろしい').
b1(e_hostile,         'hostile',         'unfriendly and against',                     '敵対的な').
b1(e_huge,            'huge',            'very big',                                   '巨大な').
b1(e_ideal,           'ideal',           'the best possible',                          '理想的な').
b1(e_identical,       'identical',       'exactly the same',                           'まったく同じ').
b1(e_immediate,       'immediate',       'happening at once',                          '即座の').
b1(e_impressive,      'impressive',      'making you admire it',                       '印象的な').
b1(e_inappropriate,   'inappropriate',   'not suitable',                               '不適切な').
b1(e_incredible,      'incredible',      'hard to believe',                            '信じられない').
b1(e_incredibly,      'incredibly',      'extremely',                                  '信じられないほど').
b1(e_indeed,          'indeed',          'truly, really',                              '実に').
b1(e_independent,     'independent',     'not controlled by others',                   '自立した').
b1(e_inevitable,      'inevitable',      'certain to happen',                          '避けられない').
b1(e_initial,         'initial',         'happening at the start',                     '初期の').
b1(e_inner,           'inner',           'inside, near the center',                    '内側の').
b1(e_instantly,       'instantly',       'at once',                                    '即座に').
b1(e_internal,        'internal',        'on the inside',                              '内部の').
b1(e_intimate,        'intimate',        'very close and personal',                    '親密な').
b1(e_invisible,       'invisible',       'not able to be seen',                        '目に見えない').
b1(e_ironic,          'ironic',          'the opposite of what you expect',            '皮肉な').
b1(e_irrelevant,      'irrelevant',      'not connected to the matter',                '無関係な').
b1(e_isolated,        'isolated',        'far away from others',                       '孤立した').
b1(e_kindly,          'kindly',          'in a kind way',                              '親切に').
b1(e_last,            'last',            'coming after all others',                    '最後の').
b1(e_late,            'late',            'after the expected time',                    '遅れた').
b1(e_lately,          'lately',          'in the past few days or weeks',              '近ごろ').
b1(e_latest,          'latest',          'the newest',                                 '最新の').
b1(e_lightly,         'lightly',         'gently, with little force',                  '軽く').
b1(e_limited,         'limited',         'small in amount',                            '限られた').
b1(e_literally,       'literally',       'exactly as the words say',                   '文字どおり').
b1(e_logical,         'logical',         'following clear reasoning',                  '論理的な').
b1(e_magnificent,     'magnificent',     'very grand and fine',                        '壮大な').
b1(e_major,           'major',           'large and serious',                          '重大な').
b1(e_massive,         'massive',         'very large and heavy',                       '大規模な').
b1(e_mature,          'mature',          'grown-up in thinking',                       '成熟した').
b1(e_maybe,           'maybe',           'it could be',                                'たぶん').
b1(e_medium,          'medium',          'middle in size',                             '中くらいの').
b1(e_mentally,        'mentally',        'in the mind',                                '精神的に').
b1(e_merely,          'merely',          'only',                                       '単に').
b1(e_messy,           'messy',           'untidy and dirty',                           '散らかった').
b1(e_minor,           'minor',           'small and not important',                    '軽微な').
b1(e_mixed,           'mixed',           'of different kinds together',                '混ざった').
b1(e_mobile,          'mobile',          'able to move or be moved',                   '移動式の').
b1(e_mostly,          'mostly',          'mainly',                                     '大部分は').
b1(e_multiple,        'multiple',        'many',                                       '複数の').
b1(e_mutual,          'mutual',          'shared by both sides',                       '相互の').
b1(e_naturally,       'naturally',       'as you would expect',                        '当然').
b1(e_neat,            'neat',            'tidy and in order',                          'きちんとした').
b1(e_negative,        'negative',        'seeing the bad side',                        '否定的な').
b1(e_nevertheless,    'nevertheless',    'in spite of that',                           'それにもかかわらず').
b1(e_next,            'next',            'coming straight after',                      '次の').
b1(e_normal,          'normal',          'as it should be, not strange',               '正常な').
b1(e_normally,        'normally',        'usually',                                    '通常は').
b1(e_nowadays,        'nowadays',        'at the present time',                        '今日では').
b1(e_occasionally,    'occasionally',    'now and then',                               '時折').
b1(e_occupied,        'occupied',        'being used by someone',                      '使用中の').
b1(e_odd,             'odd',             'strange, not usual',                         '変わった').
b1(e_offensive,       'offensive',       'rude and insulting',                         '侮辱的な').
b1(e_once,            'once',            'one time',                                   '一度').
b1(e_ordinary,        'ordinary',        'not special in any way',                     '平凡な').
b1(e_original,        'original',        'first, not a copy',                          '元の').
b1(e_originally,      'originally',      'at first, in the beginning',                 'もともと').
b1(e_otherwise,       'otherwise',       'if not, or else',                            'さもなければ').
b1(e_outer,           'outer',           'on the outside',                             '外側の').
b1(e_outrageous,      'outrageous',      'shocking and unfair',                        'とんでもない').
b1(e_outstanding,     'outstanding',     'much better than others',                    '傑出した').
b1(e_overwhelming,    'overwhelming',    'very great or strong',                       '圧倒的な').
b1(e_particular,      'particular',      'this one and not others',                    '特定の').
b1(e_particularly,    'particularly',    'more than usually',                          'とりわけ').
b1(e_passionate,      'passionate',      'full of strong feeling',                     '情熱的な').
b1(e_perfect,         'perfect',         'with no faults',                             '完璧な').
b1(e_perfectly,       'perfectly',       'completely, with no fault',                  '完全に').
b1(e_permanent,       'permanent',       'lasting for good',                           '永久的な').
b1(e_permanently,     'permanently',     'forever',                                    '永久に').
b1(e_pointless,       'pointless',       'with no purpose',                            '無意味な').
b1(e_popular,         'popular',         'liked by many people',                       '人気のある').
b1(e_positive,        'positive',        'seeing the good side',                       '肯定的な').
b1(e_potential,       'potential',       'possible in the future',                     '潜在的な').
b1(e_potentially,     'potentially',     'possibly in the future',                     '潜在的に').
b1(e_powerful,        'powerful',        'having great force',                         '強力な').
b1(e_practical,       'practical',       'useful in real life',                        '実用的な').
b1(e_precise,         'precise',         'exact in every detail',                      '精密な').
b1(e_precisely,       'precisely',       'exactly',                                    '正確に').
b1(e_present,         'present',         'happening now',                              '現在の').
b1(e_pretty,          'pretty',          'fairly, rather',                             '結構').
b1(e_previous,        'previous',        'coming before',                              '以前の').
b1(e_previously,      'previously',      'at an earlier time',                         '以前に').
b1(e_primary,         'primary',         'first in order or importance',               '第一の').
b1(e_prior,           'prior',           'earlier, before',                            '事前の').
b1(e_proper,          'proper',          'right and suitable',                         '適切な').
b1(e_properly,        'properly',        'in the right way',                           'きちんと').
b1(e_psychological,   'psychological',   'about the mind',                             '心理的な').
b1(e_pure,            'pure',            'not mixed with anything',                    '純粋な').
b1(e_purple,          'purple',          'red and blue mixed',                         '紫色の').
b1(e_qualified,       'qualified',       'having the right training',                  '資格のある').
b1(e_quick,           'quick',           'done in a short time',                       '素早い').
b1(e_quite,           'quite',           'to a large degree',                          'かなり').
b1(e_random,          'random',          'chosen by chance',                           '無作為の').
b1(e_rapid,           'rapid',           'very quick',                                 '急速な').
b1(e_rational,        'rational',        'based on reason',                            '合理的な').
b1(e_real,            'real',            'true, not made up',                          '本物の').
b1(e_realistic,       'realistic',       'seeing things as they are',                  '現実的な').
b1(e_regular,         'regular',         'happening at fixed times',                   '定期的な').
b1(e_regularly,       'regularly',       'at fixed times',                             '定期的に').
b1(e_related,         'related',         'connected',                                  '関連した').
b1(e_relevant,        'relevant',        'connected to the subject',                   '関連のある').
b1(e_reliable,        'reliable',        'able to be trusted',                         '信頼できる').
b1(e_remarkable,      'remarkable',      'worth noticing',                             '注目すべき').
b1(e_reserved,        'reserved',        'kept for someone',                           '予約済みの').
b1(e_responsible,     'responsible',     'having to look after something',             '責任のある').
b1(e_revolutionary,   'revolutionary',   'completely new and different',               '革命的な').
b1(e_ridiculous,      'ridiculous',      'silly enough to laugh at',                   'ばかばかしい').
b1(e_rotten,          'rotten',          'gone bad',                                   '腐った').
b1(e_secretly,        'secretly',        'without others knowing',                     'こっそり').
b1(e_sensible,        'sensible',        'having good judgment',                       '分別のある').
b1(e_significant,     'significant',     'large enough to matter',                     '著しい').
b1(e_silly,           'silly',           'foolish, not serious',                       'ばかな').
b1(e_sincere,         'sincere',         'honest and meant',                           '心からの').
b1(e_slight,          'slight',          'small in amount',                            'わずかな').
b1(e_slightly,        'slightly',        'a little',                                   'わずかに').
b1(e_smart,           'smart',           'quick to learn',                             '頭のいい').
b1(e_someday,         'someday',         'at some time in the future',                 'いつか').
b1(e_somehow,         'somehow',         'in some way not known',                      'なんとかして').
b1(e_somewhat,        'somewhat',        'to some degree',                             'やや').
b1(e_sophisticated,   'sophisticated',   'refined and advanced',                       '洗練された').
b1(e_southern,        'southern',        'in or from the south',                       '南の').
b1(e_specific,        'specific',        'exact and particular',                       '具体的な').
b1(e_spectacular,     'spectacular',     'very impressive to see',                     '壮観な').
b1(e_steady,          'steady',          'firm and regular',                           '安定した').
b1(e_sticky,          'sticky',          'that sticks to things',                      'べとべとした').
b1(e_stiff,           'stiff',           'hard to bend or move',                       'こわばった').
b1(e_still,           'still',           'even now',                                   'まだ').
b1(e_stunning,        'stunning',        'very beautiful',                             '息をのむような').
b1(e_subtle,          'subtle',          'small and hard to notice',                   '微妙な').
b1(e_successful,      'successful',      'having done well',                           '成功した').
b1(e_successfully,    'successfully',    'with success',                               '首尾よく').
b1(e_sudden,          'sudden',          'quick and not expected',                     '突然の').
b1(e_sufficient,      'sufficient',      'as much as needed',                          '不足のない').
b1(e_suitable,        'suitable',        'right for a purpose',                        '適した').
b1(e_superior,        'superior',        'better than others',                         '優位な').
b1(e_sure,            'sure',            'having no doubt',                            '確かな').
b1(e_surely,          'surely',          'it must be that',                            'きっと').
b1(e_surrounding,     'surrounding',     'all around',                                 '周囲の').
b1(e_technical,       'technical',       'about machines and skills',                  '技術的な').
b1(e_technically,     'technically',     'strictly speaking',                          '厳密に言えば').
b1(e_temporarily,     'temporarily',     'for a short time only',                      '一時的に').
b1(e_temporary,       'temporary',       'for a short time only',                      '一時的な').
b1(e_thorough,        'thorough',        'careful about every detail',                 '徹底した').
b1(e_thoroughly,      'thoroughly',      'in every detail',                            '徹底的に').
b1(e_tiny,            'tiny',            'very small',                                 'ごく小さい').
b1(e_tragic,          'tragic',          'very sad',                                   '悲劇的な').
b1(e_tricky,          'tricky',          'hard to deal with',                          '厄介な').
b1(e_twice,           'twice',           'two times',                                  '2度').
b1(e_typical,         'typical',         'normal for its kind',                        '典型的な').
b1(e_ugly,            'ugly',            'not nice to look at',                        '醜い').
b1(e_ultimate,        'ultimate',        'final and greatest',                         '究極の').
b1(e_ultimately,      'ultimately',      'in the end',                                 '究極的に').
b1(e_unfortunate,     'unfortunate',     'unlucky',                                    '不運な').
b1(e_unfortunately,   'unfortunately',   'sadly',                                      '残念ながら').
b1(e_unique,          'unique',          'the only one of its kind',                   '独特な').
b1(e_unknown,         'unknown',         'not known',                                  '未知の').
b1(e_unlikely,        'unlikely',        'probably not going to happen',               'ありそうもない').
b1(e_unlucky,         'unlucky',         'having bad luck',                            '運の悪い').
b1(e_unnecessary,     'unnecessary',     'not needed',                                 '不必要な').
b1(e_unpleasant,      'unpleasant',      'not nice',                                   '不快な').
b1(e_unstable,        'unstable',        'likely to change or fall',                   '不安定な').
b1(e_upper,           'upper',           'higher up',                                  '上部の').
b1(e_urgent,          'urgent',          'needing action now',                         '緊急の').
b1(e_vast,            'vast',            'very large in area',                         '広大な').
b1(e_violent,         'violent',         'using force to hurt',                        '暴力的な').
b1(e_virtually,       'virtually',       'almost completely',                          '事実上').
b1(e_visible,         'visible',         'able to be seen',                            '目に見える').
b1(e_visual,          'visual',          'to do with seeing',                          '視覚的な').
b1(e_vital,           'vital',           'extremely important',                        '極めて重要な').
b1(e_weak,            'weak',            'not strong',                                 '弱い').
b1(e_weird,           'weird',           'very strange',                               '変な').
b1(e_western,         'western',         'in or from the west',                        '西の').
b1(e_wise,            'wise',            'having good judgment',                       '賢明な').
b1(e_wooden,          'wooden',          'made of wood',                               '木製の').
b1(e_worthless,       'worthless',       'having no value',                            '価値のない').
