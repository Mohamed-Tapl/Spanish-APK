# 20 Interactive Multi-Turn Mini-Dialogues (2 per each of the 10 categories)

DIALOGUES = [
    # 1. Airport & Travel (2)
    {
        "id": "dlg_airport_1",
        "category_id": "airport_travel",
        "title": "Check-in & Seat Request",
        "cefr": "A1",
        "npc_name": "Marta (Agente de vuelo)",
        "setting": "Aeropuerto de Madrid-Barajas, mostrador 12",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Buenos días! ¿A dónde viaja usted hoy? ¿Me deja su pasaporte, por favor?",
                "npc_en": "Good morning! Where are you traveling today? May I have your passport, please?",
                "npc_ar": "صباح الخير! إلى أين تسافر اليوم؟ هل تعطيني جواز سفرك من فضلك؟",
                "mode": "choice",
                "prompt": "Respond politely and hand over your passport:",
                "options": [
                    "Buenos días, viajo a Sevilla. Aquí tiene mi pasaporte.",
                    "Buenas noches, quiero comprar un coche azul.",
                    "Adiós, no tengo nada en el restaurante."
                ],
                "correct_answer": "Buenos días, viajo a Sevilla. Aquí tiene mi pasaporte.",
                "word_bank": [],
                "tip": "'Aquí tiene' is the polite way to hand someone a document when using usted."
            },
            {
                "turn_index": 1,
                "npc_es": "Perfecto. Veo que lleva una maleta para facturar. ¿Prefiere pasillo o ventanilla?",
                "npc_en": "Perfect. I see you have one suitcase to check. Do you prefer aisle or window?",
                "npc_ar": "ممتاز. أرى أن لديك حقيبة لتسجيلها. هل تفضل الممر أم النافذة؟",
                "mode": "construct",
                "prompt": "Build your seat preference in Spanish:",
                "options": [],
                "correct_answer": "Prefiero un asiento junto a la ventanilla",
                "word_bank": ["Prefiero", "un", "asiento", "junto", "a", "la", "ventanilla", "mesa"],
                "tip": "'Junto a la ventanilla' means 'next to the window'."
            },
            {
                "turn_index": 2,
                "npc_es": "Hecho. Aquí tiene su tarjeta de embarque. Sale de la puerta B14 a las diez y media.",
                "npc_en": "Done. Here is your boarding pass. It departs from gate B14 at ten thirty.",
                "npc_ar": "تم. تفضل بطاقة الصعود. تغادر من البوابة B14 في العاشرة والنصف.",
                "mode": "choice",
                "prompt": "Thank the agent and ask where gate B14 is:",
                "options": [
                    "Muchas gracias. ¿Por dónde queda la puerta B14?",
                    "De nada, la sopa está muy fría.",
                    "Perdón, ¿cuánto cuesta esta camisa?"
                ],
                "correct_answer": "Muchas gracias. ¿Por dónde queda la puerta B14?",
                "word_bank": [],
                "tip": "'¿Por dónde queda...?' is a natural way to ask which direction a place is."
            },
            {
                "turn_index": 3,
                "npc_es": "Siga todo recto pasando el control de seguridad y gire a la derecha. ¡Buen viaje!",
                "npc_en": "Go straight ahead past security control and turn right. Have a good trip!",
                "npc_ar": "سر مباشرة بعد نقطة التفتيش الأمني وانعطف يميناً. رحلة سعيدة!",
                "mode": "choice",
                "prompt": "Reply warmly before heading to security:",
                "options": [
                    "¡Estupendo, muchas gracias por su ayuda!",
                    "No importa, hasta el lunes pasado.",
                    "Tengo sueño y quiero una almohada."
                ],
                "correct_answer": "¡Estupendo, muchas gracias por su ayuda!",
                "word_bank": [],
                "tip": "'Estupendo' expresses warm appreciation when someone gives helpful directions."
            }
        ]
    },
    {
        "id": "dlg_airport_2",
        "category_id": "airport_travel",
        "title": "Train Platform & Ticket",
        "cefr": "A2",
        "npc_name": "Carlos (Taquilla)",
        "setting": "Estación de Atocha, Madrid",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Hola, ¿en qué puedo ayudarle hoy?",
                "npc_en": "Hello, how can I help you today?",
                "npc_ar": "مرحباً، كيف يمكنني مساعدتك اليوم؟",
                "mode": "construct",
                "prompt": "Ask for a round-trip ticket to Córdoba:",
                "options": [],
                "correct_answer": "Quisiera un billete de ida y vuelta a Córdoba",
                "word_bank": ["Quisiera", "un", "billete", "de", "ida", "y", "vuelta", "a", "Córdoba", "hotel"],
                "tip": "'Ida y vuelta' always means a round-trip ticket."
            },
            {
                "turn_index": 1,
                "npc_es": "El próximo tren rápido sale en veinte minutos. ¿Le viene bien ese horario?",
                "npc_en": "The next fast train leaves in twenty minutes. Does that time work for you?",
                "npc_ar": "القطار السريع القادم يغادر خلال عشرين دقيقة. هل يناسبك هذا الموعد؟",
                "mode": "choice",
                "prompt": "Confirm and ask which platform it leaves from:",
                "options": [
                    "Sí, perfecto. ¿Desde qué andén sale el tren?",
                    "No, el ascensor está roto en mi piso.",
                    "Quiero probar esta chaqueta negra."
                ],
                "correct_answer": "Sí, perfecto. ¿Desde qué andén sale el tren?",
                "word_bank": [],
                "tip": "Train platforms are 'andén' in Spanish."
            },
            {
                "turn_index": 2,
                "npc_es": "Del andén cinco, en la planta baja. Son sesenta y cuatro euros. ¿Efectivo o tarjeta?",
                "npc_en": "From platform five, on the ground floor. That is sixty-four euros. Cash or card?",
                "npc_ar": "من الرصيف خمسة في الطابق الأرضي. السعر أربعة وستون يورو. نقداً أم بالبطاقة؟",
                "mode": "choice",
                "prompt": "Choose to pay by card:",
                "options": [
                    "Con tarjeta sin contacto, por favor.",
                    "En ayunas antes del desayuno.",
                    "A la izquierda de la farmacia."
                ],
                "correct_answer": "Con tarjeta sin contacto, por favor.",
                "word_bank": [],
                "tip": "'Sin contacto' means contactless payment."
            },
            {
                "turn_index": 3,
                "npc_es": "Listo. Recuerde validar el código en el control antes de subir. ¡Buen trayecto!",
                "npc_en": "All set. Remember to scan the code at the checkpoint before boarding. Have a nice ride!",
                "npc_ar": "تم. تذكر مسح الرمز عند نقطة الفحص قبل الصعود. رحلة موفقة!",
                "mode": "construct",
                "prompt": "Thank him politely:",
                "options": [],
                "correct_answer": "Muchas gracias muy amable",
                "word_bank": ["Muchas", "gracias", "muy", "amable", "adiós", "luego"],
                "tip": "Adding 'muy amable' (very kind) makes service interactions warm."
            }
        ]
    },

    # 2. Restaurants & Cafes (2)
    {
        "id": "dlg_rest_1",
        "category_id": "restaurants_cafes",
        "title": "Ordering Lunch on the Terrace",
        "cefr": "A1",
        "npc_name": "Lucía (Camarera)",
        "setting": "Cafetería El Sol, Granada",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Buenas tardes! ¿Tiene reserva o busca mesa para ahora?",
                "npc_en": "Good afternoon! Do you have a reservation or are you looking for a table now?",
                "npc_ar": "مساء الخير! هل لديك حجز أم تبحث عن طاولة الآن؟",
                "mode": "choice",
                "prompt": "Ask for a table for two on the terrace:",
                "options": [
                    "Hola, ¿tienen una mesa libre en la terraza para dos?",
                    "Hola, perdí mi pasaporte en el aeropuerto.",
                    "Sí, quiero comprar un ordenador nuevo."
                ],
                "correct_answer": "Hola, ¿tienen una mesa libre en la terraza para dos?",
                "word_bank": [],
                "tip": "Asking '¿tienen...?' with plural refers to the restaurant staff."
            },
            {
                "turn_index": 1,
                "npc_es": "Sí, pasen a aquella mesa bajo la sombra. ¿Qué desean beber mientras miran la carta?",
                "npc_en": "Yes, go ahead to that table in the shade. What would you like to drink while you look at the menu?",
                "npc_ar": "نعم، تفضلوا إلى تلك الطاولة تحت الظل. ماذا تحبون أن تشربوا بينما تتصفحون القائمة؟",
                "mode": "construct",
                "prompt": "Order two still waters and a coffee:",
                "options": [],
                "correct_answer": "Dos aguas sin gas y un café por favor",
                "word_bank": ["Dos", "aguas", "sin", "gas", "y", "un", "café", "por", "favor", "sopa"],
                "tip": "'Agua sin gas' is still water; 'agua con gas' is sparkling."
            },
            {
                "turn_index": 2,
                "npc_es": "Enseguida. Hoy tenemos pescado fresco a la plancha y paella de verduras. ¿Qué prefieren?",
                "npc_en": "Right away. Today we have fresh grilled fish and vegetable paella. What do you prefer?",
                "npc_ar": "حالاً. لدينا اليوم سمك طازج مشوي وباييا بالخضار. ماذا تفضلون؟",
                "mode": "choice",
                "prompt": "Order both dishes to share:",
                "options": [
                    "Queremos el pescado y la paella de verduras para compartir.",
                    "No gracias, me cepillo los dientes ahora.",
                    "Prefiero una manta para el sofá."
                ],
                "correct_answer": "Queremos el pescado y la paella de verduras para compartir.",
                "word_bank": [],
                "tip": "'Para compartir' is essential in Spanish dining culture!"
            },
            {
                "turn_index": 3,
                "npc_es": "Estupendo, ahora mismo se lo traigo todo.",
                "npc_en": "Great, I will bring everything right out to you.",
                "npc_ar": "ممتاز، سأحضر لكم كل شيء فوراً.",
                "mode": "choice",
                "prompt": "Wait until after eating and ask for the bill:",
                "options": [
                    "Perdone, ¿nos trae la cuenta cuando pueda?",
                    "¿A qué hora despega el avión?",
                    "Necesito una venda para el tobillo."
                ],
                "correct_answer": "Perdone, ¿nos trae la cuenta cuando pueda?",
                "word_bank": [],
                "tip": "'Cuando pueda' keeps the request polite even when the terrace is busy."
            }
        ]
    },
    {
        "id": "dlg_rest_2",
        "category_id": "restaurants_cafes",
        "title": "Dietary Allergy Check",
        "cefr": "A2",
        "npc_name": "Javier (Camarero)",
        "setting": "Restaurante La Plaza, Toledo",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Buenas noches, ¿ya saben qué van a pedir o necesitan ayuda con algún plato?",
                "npc_en": "Good evening, do you already know what you are ordering or do you need help with any dish?",
                "npc_ar": "مساء الخير، هل تعرفون ما ستطلبون أم تحتاجون مساعدة بخصوص أي طبق؟",
                "mode": "choice",
                "prompt": "Ask about nut allergies in the salad:",
                "options": [
                    "Soy alérgico a los frutos secos, ¿la ensalada lleva alguno?",
                    "Quiero cambiar mi camisa por una talla grande.",
                    "La reunión empieza a las nueve."
                ],
                "correct_answer": "Soy alérgico a los frutos secos, ¿la ensalada lleva alguno?",
                "word_bank": [],
                "tip": "'Frutos secos' covers tree nuts and peanuts collectively."
            },
            {
                "turn_index": 1,
                "npc_es": "Esa ensalada lleva nueces, pero podemos prepararla sin ellas sin problema.",
                "npc_en": "That salad has walnuts, but we can prepare it without them no problem.",
                "npc_ar": "تلك السلطة تحتوي على الجوز، لكن يمكننا تحضيرها بدونه دون مشكلة.",
                "mode": "construct",
                "prompt": "Thank him and say you would like it without walnuts:",
                "options": [],
                "correct_answer": "Muchas gracias la quiero sin nueces",
                "word_bank": ["Muchas", "gracias", "la", "quiero", "sin", "nueces", "con", "azúcar"],
                "tip": "'La quiero' uses 'la' to refer back to 'la ensalada'."
            },
            {
                "turn_index": 2,
                "npc_es": "Anotado en la comanda. ¿Desean pedir algún postre casero después?",
                "npc_en": "Noted on the order. Would you like to order a homemade dessert afterwards?",
                "npc_ar": "تم تدوين ذلك في الطلب. هل ترغبون في طلب حلوى منزلية لاحقاً؟",
                "mode": "choice",
                "prompt": "Ask what homemade desserts they have today:",
                "options": [
                    "Sí, ¿qué postres caseros tienen hoy?",
                    "No, el andén está en la planta baja.",
                    "Trabajo de lunes a viernes en oficina."
                ],
                "correct_answer": "Sí, ¿qué postres caseros tienen hoy?",
                "word_bank": [],
                "tip": "Asking later keeps your options open."
            }
        ]
    },

    # 3. Birthdays & Celebrations (2)
    {
        "id": "dlg_bday_1",
        "category_id": "birthdays_celebrations",
        "title": "Arriving at a Birthday Party",
        "cefr": "A1",
        "npc_name": "Elena (Anfitriona)",
        "setting": "Piso de Elena, Valencia",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Qué alegría verte! Pasa, pasa, ya están casi todos en el salón.",
                "npc_en": "What a joy to see you! Come in, almost everyone is already in the living room.",
                "npc_ar": "يا لها من فرحة رؤيتك! تفضل بالدخول، الجميع تقريباً في غرفة الجلوس.",
                "mode": "choice",
                "prompt": "Wish Elena happy birthday and hand her a small gift:",
                "options": [
                    "¡Feliz cumpleaños! Te traje un pequeño detalle.",
                    "Perdone, ¿dónde está la farmacia de guardia?",
                    "Necesito imprimir mi billete de tren."
                ],
                "correct_answer": "¡Feliz cumpleaños! Te traje un pequeño detalle.",
                "word_bank": [],
                "tip": "'Traje' is the irregular preterite of 'traer' (I brought)."
            },
            {
                "turn_index": 1,
                "npc_es": "¡Ay, no hacía falta que trajeras nada! Qué bonito papel de regalo.",
                "npc_en": "Oh, you didn't need to bring anything! What pretty wrapping paper.",
                "npc_ar": "أوه، لم يكن هناك داعٍ لإحضار شيء! يا له من ورق تغليف جميل.",
                "mode": "construct",
                "prompt": "Tell her you hope she likes it:",
                "options": [],
                "correct_answer": "Espero que te guste mucho",
                "word_bank": ["Espero", "que", "te", "guste", "mucho", "llueve", "poco"],
                "tip": "'Espero que + subjuntivo (guste)' expresses a warm wish."
            },
            {
                "turn_index": 2,
                "npc_es": "¡Me encanta este libro de cocina! Vamos a cortar el pastel ahora, ¿me ayudas con las velas?",
                "npc_en": "I love this cookbook! Let's cut the cake now, will you help me with the candles?",
                "npc_ar": "أحببت كتاب الطبخ هذا جداً! لنقطع الكعكة الآن، هل تساعدني في الشموع؟",
                "mode": "choice",
                "prompt": "Agree enthusiastically and remind her to make a wish:",
                "options": [
                    "¡Claro! Pide un deseo antes de soplar las velas.",
                    "No, estoy constipado y busco el cajero.",
                    "El autobús pasa cada diez minutos."
                ],
                "correct_answer": "¡Claro! Pide un deseo antes de soplar las velas.",
                "word_bank": [],
                "tip": "'Soplar las velas' = blow out the candles."
            }
        ]
    },
    {
        "id": "dlg_bday_2",
        "category_id": "birthdays_celebrations",
        "title": "Congratulating a Friend",
        "cefr": "A2",
        "npc_name": "Mateo",
        "setting": "Terraza de celebración, Bilbao",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Por fin terminé la carrera! No me creo que ya sea arquitecto.",
                "npc_en": "I finally finished my degree! I can't believe I am an architect now.",
                "npc_ar": "أخيراً أنهيت دراستي الجامعية! لا أصدق أنني أصبحت مهندساً معمارياً الآن.",
                "mode": "choice",
                "prompt": "Congratulate Mateo warmly:",
                "options": [
                    "¡Enhorabuena por tu graduación, te lo mereces!",
                    "El grifo de la cocina pierde agua.",
                    "¿Cuál es la fecha límite del informe?"
                ],
                "correct_answer": "¡Enhorabuena por tu graduación, te lo mereces!",
                "word_bank": [],
                "tip": "'Te lo mereces' = You deserve it!"
            },
            {
                "turn_index": 1,
                "npc_es": "¡Gracias! Ha sido un año de mucho esfuerzo, pero valió la pena.",
                "npc_en": "Thanks! It has been a year of hard effort, but it was worth it.",
                "npc_ar": "شكراً! لقد كان عاماً من الجهد الكبير، لكنه استحق العناء.",
                "mode": "construct",
                "prompt": "Propose a toast to his success:",
                "options": [],
                "correct_answer": "Brindemos por tu éxito y alegría",
                "word_bank": ["Brindemos", "por", "tu", "éxito", "y", "alegría", "salida", "maleta"],
                "tip": "Remember: 'éxito' means success, never exit!"
            },
            {
                "turn_index": 2,
                "npc_es": "¡Salud! ¿Nos sacamos una foto de grupo antes de cenar?",
                "npc_en": "Cheers! Shall we take a group photo before dinner?",
                "npc_ar": "في صحتنا! هل نلتقط صورة جماعية قبل العشاء؟",
                "mode": "choice",
                "prompt": "Agree enthusiastically:",
                "options": [
                    "¡Sí, claro! Así guardamos un gran recuerdo.",
                    "No, prefiero pagar con tarjeta en la caja.",
                    "Tengo cita en la peluquería el viernes."
                ],
                "correct_answer": "¡Sí, claro! Así guardamos un gran recuerdo.",
                "word_bank": [],
                "tip": "'Un recuerdo' means a memory or keepsake."
            }
        ]
    },

    # 4. Living Room & Home (2)
    {
        "id": "dlg_home_1",
        "category_id": "living_room_home",
        "title": "Welcoming a Guest at Home",
        "cefr": "A1",
        "npc_name": "Nadia (Tu visita)",
        "setting": "Tu salón por la tarde",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Hola! Qué piso tan luminoso tienes, me encanta el salón.",
                "npc_en": "Hello! What a bright apartment you have, I love the living room.",
                "npc_ar": "مرحباً! يا لها من شقة مضيئة لديك، أعجبتني غرفة الجلوس جداً.",
                "mode": "choice",
                "prompt": "Welcome Nadia and invite her to sit on the sofa:",
                "options": [
                    "¡Gracias! Pasa y siéntate en el sofá, ponte cómoda.",
                    "Lo siento, el vuelo tiene retraso.",
                    "Toma dos pastillas después de comer."
                ],
                "correct_answer": "¡Gracias! Pasa y siéntate en el sofá, ponte cómoda.",
                "word_bank": [],
                "tip": "'Ponte cómoda' (for a woman) / 'ponte cómodo' (for a man) = make yourself comfortable."
            },
            {
                "turn_index": 1,
                "npc_es": "Muchas gracias. Hace un poco de calor fuera hoy.",
                "npc_en": "Thank you very much. It is a little hot outside today.",
                "npc_ar": "شكراً جزيلاً. الجو حار قليلاً في الخارج اليوم.",
                "mode": "construct",
                "prompt": "Offer her cool water or mint tea:",
                "options": [],
                "correct_answer": "¿Te apetece agua fresca o té verde?",
                "word_bank": ["¿Te", "apetece", "agua", "fresca", "o", "té", "verde?", "frío"],
                "tip": "'¿Te apetece...?' is an everyday Spanish way to offer food or drink."
            },
            {
                "turn_index": 2,
                "npc_es": "Un vaso de agua fresca estaría genial. ¿Cuál es tu contraseña del wifi?",
                "npc_en": "A glass of cool water would be great. What is your Wi-Fi password?",
                "npc_ar": "كوب من الماء المنعش سيكون رائعاً. ما هي كلمة مرور الواي فاي؟",
                "mode": "choice",
                "prompt": "Point to the note on the table with the Wi-Fi password:",
                "options": [
                    "Está apuntada en esa tarjeta sobre la mesa.",
                    "El médico llega en diez minutos.",
                    "Quiero devolver estos zapatos."
                ],
                "correct_answer": "Está apuntada en esa tarjeta sobre la mesa.",
                "word_bank": [],
                "tip": "'Apuntar' means to write/jot down."
            }
        ]
    },
    {
        "id": "dlg_home_2",
        "category_id": "living_room_home",
        "title": "Apartment Viewing",
        "cefr": "A2",
        "npc_name": "Sr. Gómez (Propietario)",
        "setting": "Piso en alquiler, barrio tranquilo",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Como ve, el salón es amplio y recibe sol toda la mañana.",
                "npc_en": "As you can see, the living room is spacious and gets sun all morning.",
                "npc_ar": "كما ترى، غرفة الجلوس واسعة وتدخلها الشمس طوال الصباح.",
                "mode": "choice",
                "prompt": "Ask if the apartment faces a quiet courtyard:",
                "options": [
                    "Es muy bonito. ¿El dormitorio da a un patio tranquilo?",
                    "Necesito pasta de dientes y jabón.",
                    "¿Qué postres caseros recomiendan?"
                ],
                "correct_answer": "Es muy bonito. ¿El dormitorio da a un patio tranquilo?",
                "word_bank": [],
                "tip": "'Dar a' expresses which direction a room or window faces."
            },
            {
                "turn_index": 1,
                "npc_es": "Sí, da a un patio interior sin ruido de coches. Además tiene calefacción central.",
                "npc_en": "Yes, it faces an inner courtyard without car noise. Plus it has central heating.",
                "npc_ar": "نعم، تطل على فناء داخلي دون ضوضاء سيارات. وعلاوة على ذلك فيها تدفئة مركزية.",
                "mode": "construct",
                "prompt": "Ask if internet is included in the rent:",
                "options": [],
                "correct_answer": "¿El precio incluye internet y gastos?",
                "word_bank": ["¿El", "precio", "incluye", "internet", "y", "gastos?", "camisa", "talla"],
                "tip": "'Gastos' refers to utility/building expenses."
            },
            {
                "turn_index": 2,
                "npc_es": "Incluye los gastos de comunidad; la luz e internet van aparte.",
                "npc_en": "It includes building fees; electricity and internet are separate.",
                "npc_ar": "يشمل رسوم المبنى؛ أما الكهرباء والإنترنت فبشكل منفصل.",
                "mode": "choice",
                "prompt": "Thank him and say you will confirm tomorrow:",
                "options": [
                    "De acuerdo, muchas gracias. Le confirmo mañana mismo.",
                    "Pide un deseo y sopla las velas.",
                    "Me duele mucho la garganta."
                ],
                "correct_answer": "De acuerdo, muchas gracias. Le confirmo mañana mismo.",
                "word_bank": [],
                "tip": "'Mañana mismo' adds friendly emphasis: 'as early as tomorrow'."
            }
        ]
    },

    # 5. Bedroom & Daily Routine (2)
    {
        "id": "dlg_bed_1",
        "category_id": "bedroom_daily_routine",
        "title": "Morning Routine Chat",
        "cefr": "A1",
        "npc_name": "Sofía (Compañera de piso)",
        "setting": "Pasillo del piso, 7:30 AM",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Buenos días! Qué pronto te levantaste hoy, ¿sonó el despertador?",
                "npc_en": "Good morning! How early you got up today, did the alarm go off?",
                "npc_ar": "صباح الخير! ما أبكرك في النهوض اليوم، هل رن المنبه؟",
                "mode": "choice",
                "prompt": "Say you woke up before the alarm and already made your bed:",
                "options": [
                    "Buenos días. Me desperté antes y ya hice la cama.",
                    "Buenas noches, quiero pagar la factura.",
                    "El avión aterriza en cinco minutos."
                ],
                "correct_answer": "Buenos días. Me desperté antes y ya hice la cama.",
                "word_bank": [],
                "tip": "'Hacer la cama' = to make the bed."
            },
            {
                "turn_index": 1,
                "npc_es": "Qué organizado eres. Yo dormí con la ventana abierta y pasé un poco de frío.",
                "npc_en": "How organized you are. I slept with the window open and felt a bit cold.",
                "npc_ar": "كم أنت منظم! نمت والنافذة مفتوحة وشعرت ببعض البرد.",
                "mode": "construct",
                "prompt": "Suggest she take another blanket from the closet:",
                "options": [],
                "correct_answer": "Hay otra manta en el armario",
                "word_bank": ["Hay", "otra", "manta", "en", "el", "armario", "tenedor", "calle"],
                "tip": "'Hay' works for both singular and plural ('there is / there are')."
            },
            {
                "turn_index": 2,
                "npc_es": "Gracias, la cogeré esta noche. ¿Desayunamos juntos antes de salir?",
                "npc_en": "Thanks, I will grab it tonight. Shall we have breakfast together before leaving?",
                "npc_ar": "شكراً، سآخذها الليلة. هل نفطر معاً قبل الخروج؟",
                "mode": "choice",
                "prompt": "Accept happily:",
                "options": [
                    "¡Sí, claro! Voy preparando el café y las tostadas.",
                    "No puedo, está prohibido aparcar aquí.",
                    "La farmacia está cerrada los domingos."
                ],
                "correct_answer": "¡Sí, claro! Voy preparando el café y las tostadas.",
                "word_bank": [],
                "tip": "'Ir + gerundio' ('voy preparando') means 'I am going to start preparing right now'."
            }
        ]
    },
    {
        "id": "dlg_bed_2",
        "category_id": "bedroom_daily_routine",
        "title": "Evening Sleep Habits",
        "cefr": "A2",
        "npc_name": "Pablo (Amigo)",
        "setting": "Charla después de cenar",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Últimamente me cuesta muchísimo dormirme antes de la una.",
                "npc_en": "Lately I struggle a lot to fall asleep before one a.m.",
                "npc_ar": "في الآونة الأخيرة أجد صعوبة بالغة في النوم قبل الواحدة ليلاً.",
                "mode": "choice",
                "prompt": "Give him friendly advice about avoiding screens and coffee:",
                "options": [
                    "Deberías dejar el móvil fuera de la cama y evitar el café tarde.",
                    "Toma la segunda salida en la rotonda.",
                    "Aquí tienes el recibo de la zapatería."
                ],
                "correct_answer": "Deberías dejar el móvil fuera de la cama y evitar el café tarde.",
                "word_bank": [],
                "tip": "'Deberías + infinitive' gives gentle advice ('You should...')."
            },
            {
                "turn_index": 1,
                "npc_es": "Tienes razón, siempre miro mensajes en la almohada. ¿Y tú qué haces antes de dormir?",
                "npc_en": "You're right, I always check messages on the pillow. And what do you do before sleeping?",
                "npc_ar": "معك حق، دائماً أتفقد الرسائل على الوسادة. وأنت ماذا تفعل قبل النوم؟",
                "mode": "construct",
                "prompt": "Say you read a book with a soft lamp:",
                "options": [],
                "correct_answer": "Leo un libro con luz suave",
                "word_bank": ["Leo", "un", "libro", "con", "luz", "suave", "fuerte", "ruido"],
                "tip": "'Con luz suave' = with soft light."
            },
            {
                "turn_index": 2,
                "npc_es": "Buen hábito, voy a probarlo esta misma noche.",
                "npc_en": "Good habit, I am going to try it tonight.",
                "npc_ar": "عادة جيدة، سأجربها هذه الليلة نفسها.",
                "mode": "choice",
                "prompt": "Wish him a good night:",
                "options": [
                    "¡Que descanses bien, hasta mañana!",
                    "¿Cuánto cuesta el billete de ida?",
                    "Me probé dos camisas azules."
                ],
                "correct_answer": "¡Que descanses bien, hasta mañana!",
                "word_bank": [],
                "tip": "'¡Que descanses!' is the classic warm Spanish goodnight wish."
            }
        ]
    },

    # 6. Bathroom & Personal Care (2)
    {
        "id": "dlg_bath_1",
        "category_id": "bathroom_personal_care",
        "title": "Hotel Bathroom Amenities",
        "cefr": "A1",
        "npc_name": "Recepción del Hotel",
        "setting": "Recepción, Hotel Marina",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Buenas tardes, recepción. ¿En qué podemos ayudarle en su habitación?",
                "npc_en": "Good afternoon, reception. How can we help you in your room?",
                "npc_ar": "مساء الخير، الاستقبال. كيف يمكننا مساعدتك في غرفتك؟",
                "mode": "choice",
                "prompt": "Politely say there are no clean towels and ask for two:",
                "options": [
                    "Perdone, faltan toallas limpias en el baño. ¿Nos suben dos?",
                    "Quiero pedir paella y agua del grifo.",
                    "¿Dónde queda el andén número tres?"
                ],
                "correct_answer": "Perdone, faltan toallas limpias en el baño. ¿Nos suben dos?",
                "word_bank": [],
                "tip": "'¿Nos suben...?' means 'Could you send up to us...?'"
            },
            {
                "turn_index": 1,
                "npc_es": "Por supuesto, enseguida sube el personal con toallas. ¿Necesita jabón o champú también?",
                "npc_en": "Of course, staff will come right up with towels. Do you need soap or shampoo as well?",
                "npc_ar": "بالطبع، سيصعد الموظف فوراً بالمناشف. هل تحتاج صابوناً أو شامبو أيضاً؟",
                "mode": "construct",
                "prompt": "Ask for a hair dryer if they have one:",
                "options": [],
                "correct_answer": "Solo un secador de pelo por favor",
                "word_bank": ["Solo", "un", "secador", "de", "pelo", "por", "favor", "tenedor"],
                "tip": "'Secador de pelo' = hair dryer."
            },
            {
                "turn_index": 2,
                "npc_es": "Ya hay uno guardado en el cajón bajo el espejo. En cinco minutos llaman a su puerta.",
                "npc_en": "There is already one stored in the drawer under the mirror. In five minutes they will knock on your door.",
                "npc_ar": "يوجد واحد محفوظ بالفعل في الدرج تحت المرآة. خلال خمس دقائق سيطرقون بابك.",
                "mode": "choice",
                "prompt": "Thank reception:",
                "options": [
                    "Perfecto, muchas gracias por la rapidez.",
                    "Tengo alergia a las nueces.",
                    "Vamos a brindar por tu cumpleaños."
                ],
                "correct_answer": "Perfecto, muchas gracias por la rapidez.",
                "word_bank": [],
                "tip": "'Gracias por la rapidez' = Thank you for the quick response."
            }
        ]
    },
    {
        "id": "dlg_bath_2",
        "category_id": "bathroom_personal_care",
        "title": "Buying Personal Care Items",
        "cefr": "A2",
        "npc_name": "Dependienta (Perfumería)",
        "setting": "Tienda de cuidado personal",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Hola, ¿busca algún producto en concreto hoy?",
                "npc_en": "Hello, are you looking for any specific product today?",
                "npc_ar": "مرحباً، هل تبحث عن منتج محدد اليوم؟",
                "mode": "choice",
                "prompt": "Ask for toothpaste, sunscreen, and a soft toothbrush:",
                "options": [
                    "Sí, necesito pasta de dientes, protector solar y un cepillo suave.",
                    "Sí, busco billetes de tren para mañana.",
                    "No, el salón tiene mucha luz natural."
                ],
                "correct_answer": "Sí, necesito pasta de dientes, protector solar y un cepillo suave.",
                "word_bank": [],
                "tip": "For toothbrushes, 'suave' means soft bristles; 'medio' is medium."
            },
            {
                "turn_index": 1,
                "npc_es": "Aquí tiene el cepillo y la pasta. ¿Qué factor prefiere para el protector solar?",
                "npc_en": "Here are the toothbrush and toothpaste. What SPF factor do you prefer for the sunscreen?",
                "npc_ar": "تفضل الفرشاة والمعجون. ما درجة الحماية التي تفضلها لواقي الشمس؟",
                "mode": "construct",
                "prompt": "Ask for high protection for sensitive skin:",
                "options": [],
                "correct_answer": "Uno alto para piel sensible por favor",
                "word_bank": ["Uno", "alto", "para", "piel", "sensible", "por", "favor", "bajo"],
                "tip": "Remember: 'sensible' means sensitive!"
            },
            {
                "turn_index": 2,
                "npc_es": "Este factor cincuenta sin perfume es ideal. ¿Quiere bolsa?",
                "npc_en": "This fragrance-free SPF 50 is ideal. Would you like a bag?",
                "npc_ar": "هذا الواقي بعامل حماية 50 وخالٍ من العطور مثالي. هل تريد كيساً؟",
                "mode": "choice",
                "prompt": "Decline the bag politely because you have your own:",
                "options": [
                    "No hace falta, traje mi propia bolsa de tela.",
                    "Sí, me duelen los pies de caminar.",
                    "Quedamos el jueves en la biblioteca."
                ],
                "correct_answer": "No hace falta, traje mi propia bolsa de tela.",
                "word_bank": [],
                "tip": "'No hace falta' is a natural, polite way to say 'no need'."
            }
        ]
    },

    # 7. Shopping & Bargaining (2)
    {
        "id": "dlg_shop_1",
        "category_id": "shopping_bargaining",
        "title": "Trying On a Jacket",
        "cefr": "A2",
        "npc_name": "Dependiente (Tienda de ropa)",
        "setting": "Tienda de ropa, calle Gran Vía",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Buenas tardes! ¿Le ayudo con alguna talla o color?",
                "npc_en": "Good afternoon! Can I help you with any size or color?",
                "npc_ar": "مساء الخير! هل أساعدك في أي مقاس أو لون؟",
                "mode": "choice",
                "prompt": "Ask to try on the navy jacket in size medium:",
                "options": [
                    "Sí, ¿puedo probarme esta chaqueta azul en la talla mediana?",
                    "Sí, quisiera pedir un té con menta.",
                    "No, estoy buscando la comisaría."
                ],
                "correct_answer": "Sí, ¿puedo probarme esta chaqueta azul en la talla mediana?",
                "word_bank": [],
                "tip": "'Probarse' (reflexive) means to try on clothes."
            },
            {
                "turn_index": 1,
                "npc_es": "Claro, los probadores están al fondo a la derecha. ¿Cómo le queda?",
                "npc_en": "Sure, the fitting rooms are at the back on the right. How does it fit you?",
                "npc_ar": "بالتأكيد، غرف القياس في الخلف على اليمين. كيف يناسبك المقاس؟",
                "mode": "construct",
                "prompt": "Say it fits tightly in the shoulders and ask for a larger size:",
                "options": [],
                "correct_answer": "Me queda estrecha ¿tienen una talla más grande?",
                "word_bank": ["Me", "queda", "estrecha", "¿tienen", "una", "talla", "más", "grande?", "dulce"],
                "tip": "'Me queda + adjective' describes how clothes fit."
            },
            {
                "turn_index": 2,
                "npc_es": "Sí, pruebe la grande. Esta sí le va perfecta y además hoy tiene veinte por ciento de descuento.",
                "npc_en": "Yes, try the large. This one fits you great and today it has twenty percent off.",
                "npc_ar": "نعم، جرب المقاس الكبير. هذا يناسبك تماماً وعلاوة على ذلك عليه خصم عشرين بالمائة اليوم.",
                "mode": "choice",
                "prompt": "Say you will take it and ask for a gift receipt just in case:",
                "options": [
                    "Me la llevo. ¿Me pone el ticket regalo por si acaso?",
                    "No importa, prefiero la cama blanda.",
                    "El vuelo sale del mostrador cinco."
                ],
                "correct_answer": "Me la llevo. ¿Me pone el ticket regalo por si acaso?",
                "word_bank": [],
                "tip": "'Me la llevo' = I'll take it (referring to feminine 'chaqueta')."
            }
        ]
    },
    {
        "id": "dlg_shop_2",
        "category_id": "shopping_bargaining",
        "title": "Craft Market Negotiation",
        "cefr": "B1",
        "npc_name": "Artesano (Mercado)",
        "setting": "Mercado de artesanía, Sevilla",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Pase y mire sin compromiso, toda esta cerámica está pintada a mano.",
                "npc_en": "Come look with no obligation, all this pottery is hand-painted.",
                "npc_ar": "تفضل وألقِ نظرة دون التزام، كل هذا الخزف مرسوم يدوياً.",
                "mode": "choice",
                "prompt": "Praise the plates and ask how much two bowls cost:",
                "options": [
                    "Son preciosos. ¿Cuánto cuestan estos dos cuencos pequeños?",
                    "Me duele la espalda desde ayer.",
                    "¿Dónde se tramita el carné de biblioteca?"
                ],
                "correct_answer": "Son preciosos. ¿Cuánto cuestan estos dos cuencos pequeños?",
                "word_bank": [],
                "tip": "Complimenting craftwork opens warm conversation at local markets."
            },
            {
                "turn_index": 1,
                "npc_es": "Cada uno cuesta dieciocho euros, son piezas únicas de Triana.",
                "npc_en": "Each one costs eighteen euros, they are unique pieces from Triana.",
                "npc_ar": "كل قطعة تكلف ثمانية عشر يورو، إنها قطع فريدة من تريانا.",
                "mode": "construct",
                "prompt": "Politely ask for a discount if you take two:",
                "options": [],
                "correct_answer": "Si me llevo dos ¿me hace descuento?",
                "word_bank": ["Si", "me", "llevo", "dos", "¿me", "hace", "descuento?", "multa"],
                "tip": "'Hacer descuento' is the standard phrase for giving a discount."
            },
            {
                "turn_index": 2,
                "npc_es": "Venga, se los dejo en treinta euros los dos bien envueltos para el viaje.",
                "npc_en": "Alright, I'll let you have both for thirty euros well wrapped for the trip.",
                "npc_ar": "حسناً، أتركهما لك بثلاثين يورو مع تغليف جيد للسفر.",
                "mode": "choice",
                "prompt": "Accept happily and pay in cash:",
                "options": [
                    "Trato hecho, muchas gracias. Aquí tiene en efectivo.",
                    "Tengo que cambiar la contraseña del wifi.",
                    "No me di cuenta de la hora."
                ],
                "correct_answer": "Trato hecho, muchas gracias. Aquí tiene en efectivo.",
                "word_bank": [],
                "tip": "'Trato hecho' = Deal!"
            }
        ]
    },

    # 8. Socializing & Small Talk (2)
    {
        "id": "dlg_soc_1",
        "category_id": "socializing_small_talk",
        "title": "Meeting Someone New at an Exchange",
        "cefr": "A1",
        "npc_name": "Clara",
        "setting": "Intercambio de idiomas en una cafetería",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡Hola! Soy Clara. ¿Es tu primera vez en este intercambio?",
                "npc_en": "Hi! I am Clara. Is it your first time at this language exchange?",
                "npc_ar": "مرحباً! أنا كلارا. هل هذه أول مرة لك في هذا التبادل اللغوي؟",
                "mode": "choice",
                "prompt": "Introduce yourself and say you have been learning for two months:",
                "options": [
                    "¡Hola, Clara! Encantado. Llevo dos meses estudiando español.",
                    "Sí, quiero un billete de ida y vuelta.",
                    "La ducha está al fondo del pasillo."
                ],
                "correct_answer": "¡Hola, Clara! Encantado. Llevo dos meses estudiando español.",
                "word_bank": [],
                "tip": "'Llevo + tiempo + gerundio' describes how long you have been doing something."
            },
            {
                "turn_index": 1,
                "npc_es": "¡Pues hablas muy bien para llevar solo dos meses! ¿A qué te dedicas?",
                "npc_en": "Well you speak very well for only two months! What do you do for work?",
                "npc_ar": "حسناً، تتحدث جيداً جداً بالنسبة لشهرين فقط! ما مجال عملك؟",
                "mode": "construct",
                "prompt": "Say you work in technology and love traveling:",
                "options": [],
                "correct_answer": "Trabajo en tecnología y me encanta viajar",
                "word_bank": ["Trabajo", "en", "tecnología", "y", "me", "encanta", "viajar", "llover"],
                "tip": "Remember 'me encanta' uses singular when followed by an infinitive ('viajar')."
            },
            {
                "turn_index": 2,
                "npc_es": "¡Qué bien! Si quieres, la semana que viene quedamos otra vez para practicar.",
                "npc_en": "How nice! If you want, next week we can meet up again to practice.",
                "npc_ar": "رائع! إذا أردت، نلتقي الأسبوع القادم مرة أخرى للتدرب.",
                "mode": "choice",
                "prompt": "Accept and suggest Thursday afternoon:",
                "options": [
                    "¡Por supuesto! ¿Te viene bien el jueves por la tarde?",
                    "No gracias, el termómetro marca treinta y siete.",
                    "Dejé las maletas en la consigna."
                ],
                "correct_answer": "¡Por supuesto! ¿Te viene bien el jueves por la tarde?",
                "word_bank": [],
                "tip": "'¿Te viene bien...?' = Does [day/time] work for you?"
            }
        ]
    },
    {
        "id": "dlg_soc_2",
        "category_id": "socializing_small_talk",
        "title": "Catching Up With a Friend",
        "cefr": "B1",
        "npc_name": "Diego",
        "setting": "Plaza del barrio, sábado",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "¡No puede ser! ¡Cuánto tiempo sin verte! ¿Qué tal te va todo?",
                "npc_en": "No way! Long time no see! How is everything going for you?",
                "npc_ar": "لا أصدق! مر وقت طويل دون أن أراك! كيف تسير أمورك؟",
                "mode": "choice",
                "prompt": "Say everything is great and you recently moved to this neighborhood:",
                "options": [
                    "¡Hola, Diego! Todo genial, me mudé a este barrio hace un mes.",
                    "Quiero devolver este abrigo porque tiene una tara.",
                    "Cada ocho horas debo tomar una pastilla."
                ],
                "correct_answer": "¡Hola, Diego! Todo genial, me mudé a este barrio hace un mes.",
                "word_bank": [],
                "tip": "'Hace + time' at the end of a preterite sentence means '... ago'."
            },
            {
                "turn_index": 1,
                "npc_es": "¡Qué pequeño es el mundo! Yo vivo a dos calles de aquí. ¿Nos tomamos un café rápido?",
                "npc_en": "What a small world! I live two streets from here. Shall we grab a quick coffee?",
                "npc_ar": "ما أصغر العالم! أسكن على بعد شارعين من هنا. هل نشرب قهوة سريعة؟",
                "mode": "construct",
                "prompt": "Accept and say today it is on you:",
                "options": [],
                "correct_answer": "¡Claro hoy invito yo al café!",
                "word_bank": ["¡Claro", "hoy", "invito", "yo", "al", "café!", "multa", "suelo"],
                "tip": "'Hoy invito yo' is the friendly Spanish way to insist on treating someone."
            },
            {
                "turn_index": 2,
                "npc_es": "Bueno, acepto, pero la próxima ronda corre de mi cuenta.",
                "npc_en": "Well, I accept, but the next round is on me.",
                "npc_ar": "حسناً أقبل، لكن المرة القادمة على حسابي.",
                "mode": "choice",
                "prompt": "Agree and suggest sitting on the terrace:",
                "options": [
                    "Trato hecho. ¿Nos sentamos en aquella mesa de la terraza?",
                    "Necesito un certificado médico para la universidad.",
                    "El ascensor llega hasta el quinto piso."
                ],
                "correct_answer": "Trato hecho. ¿Nos sentamos en aquella mesa de la terraza?",
                "word_bank": [],
                "tip": "Natural back-and-forth reciprocity is key in Spanish hospitality."
            }
        ]
    },

    # 9. Emergencies & Pharmacy (2)
    {
        "id": "dlg_emerg_1",
        "category_id": "emergencies_pharmacy",
        "title": "At the Pharmacy With a Cold",
        "cefr": "A2",
        "npc_name": "Farmacéutica",
        "setting": "Farmacia Central",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Buenas tardes, pase. ¿Qué síntomas tiene exactamente?",
                "npc_en": "Good afternoon, come in. What symptoms do you have exactly?",
                "npc_ar": "مساء الخير، تفضل. ما الأعراض التي تعاني منها بالضبط؟",
                "mode": "choice",
                "prompt": "Explain you have a dry cough and sore throat since yesterday:",
                "options": [
                    "Tengo tos seca y me duele la garganta desde ayer.",
                    "Quiero reservar una habitación doble con balcón.",
                    "El menú del día cuesta doce euros."
                ],
                "correct_answer": "Tengo tos seca y me duele la garganta desde ayer.",
                "word_bank": [],
                "tip": "'Desde ayer' works with present tense in Spanish for ongoing symptoms."
            },
            {
                "turn_index": 1,
                "npc_es": "¿Tiene fiebre o es alérgico a algún medicamento?",
                "npc_en": "Do you have a fever or are you allergic to any medication?",
                "npc_ar": "هل لديك حمى أم لديك حساسية من أي دواء؟",
                "mode": "construct",
                "prompt": "Say you do not have a fever and have no allergies:",
                "options": [],
                "correct_answer": "No tengo fiebre ni alergias",
                "word_bank": ["No", "tengo", "fiebre", "ni", "alergias", "velas", "maletas"],
                "tip": "'Ni' connects negative items cleanly ('neither/nor')."
            },
            {
                "turn_index": 2,
                "npc_es": "Le recomiendo este jarabe natural y pastillas para suavizar la garganta. Tome una cucharada cada ocho horas.",
                "npc_en": "I recommend this natural syrup and lozenges to soothe your throat. Take one spoonful every eight hours.",
                "npc_ar": "أنصحك بهذا الشراب الطبيعي وأقراص لتلطيف الحلق. تناول ملعقة كل ثماني ساعات.",
                "mode": "choice",
                "prompt": "Ask whether it should be taken on a full or empty stomach:",
                "options": [
                    "Gracias. ¿Se toma con comida o en ayunas?",
                    "¿A qué hora abren los probadores?",
                    "Felicidades al cocinero por la sopa."
                ],
                "correct_answer": "Gracias. ¿Se toma con comida o en ayunas?",
                "word_bank": [],
                "tip": "Always check food/timing instructions with '¿Se toma...?'"
            }
        ]
    },
    {
        "id": "dlg_emerg_2",
        "category_id": "emergencies_pharmacy",
        "title": "Twisted Ankle & Urgent Care",
        "cefr": "B1",
        "npc_name": "Enfermero (Urgencias)",
        "setting": "Centro de Salud, sala de triaje",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Hola, siéntese aquí con cuidado. ¿Qué le ha pasado?",
                "npc_en": "Hello, sit down here carefully. What happened to you?",
                "npc_ar": "مرحباً، اجلس هنا بحذر. ماذا حدث لك؟",
                "mode": "choice",
                "prompt": "Explain that you twisted your ankle going down the stairs:",
                "options": [
                    "Me torcí el tobillo al bajar las escaleras del metro.",
                    "He olvidado la contraseña del ordenador.",
                    "Celebramos el aniversario en familia."
                ],
                "correct_answer": "Me torcí el tobillo al bajar las escaleras del metro.",
                "word_bank": [],
                "tip": "'Al + infinitive' means 'when/upon doing something'."
            },
            {
                "turn_index": 1,
                "npc_es": "Entiendo, está algo inflamado. ¿Tiene su tarjeta del seguro médico a mano?",
                "npc_en": "I see, it is somewhat swollen. Do you have your health insurance card handy?",
                "npc_ar": "فهمت، إنه متورم بعض الشيء. هل بطاقة التأمين الصحي معك؟",
                "mode": "construct",
                "prompt": "Say yes, here is the policy and passport:",
                "options": [],
                "correct_answer": "Sí aquí están mi póliza y pasaporte",
                "word_bank": ["Sí", "aquí", "están", "mi", "póliza", "y", "pasaporte", "toalla"],
                "tip": "Use plural 'están' when presenting two items."
            },
            {
                "turn_index": 2,
                "npc_es": "Gracias. Le pondremos hielo, una venda elástica y un calmante suave. ¿Necesita justificante médico?",
                "npc_en": "Thank you. We will put ice, an elastic bandage, and a mild pain reliever on it. Do you need a medical note?",
                "npc_ar": "شكراً. سنضع ثلجاً وضمادة مرنة ومسكن ألم خفيفاً. هل تحتاج تقريراً طبياً؟",
                "mode": "choice",
                "prompt": "Say yes, for your university or work:",
                "options": [
                    "Sí, por favor, para justificar mi ausencia en el trabajo.",
                    "No, prefiero una almohada firme.",
                    "¿Cuál es la especialidad de la casa?"
                ],
                "correct_answer": "Sí, por favor, para justificar mi ausencia en el trabajo.",
                "word_bank": [],
                "tip": "'Justificar mi ausencia' is the exact formal term for work/school."
            }
        ]
    },

    # 10. Work & University (2)
    {
        "id": "dlg_work_1",
        "category_id": "work_university",
        "title": "Project Deadline Discussion",
        "cefr": "B1",
        "npc_name": "Laura (Directora de proyecto)",
        "setting": "Sala de reuniones 3",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Buenos días. ¿Cómo lleváis el borrador del informe trimestral?",
                "npc_en": "Good morning. How are you all coming along with the quarterly report draft?",
                "npc_ar": "صباح الخير. كيف تسير أموركم مع مسودة التقرير الفصلي؟",
                "mode": "choice",
                "prompt": "Say the draft is almost ready and ask to postpone final delivery by one day:",
                "options": [
                    "Casi está listo. ¿Podríamos aplazar la entrega hasta el jueves?",
                    "Me acosté tarde y no puse el despertador.",
                    "¿Me pesa medio kilo de fresas?"
                ],
                "correct_answer": "Casi está listo. ¿Podríamos aplazar la entrega hasta el jueves?",
                "word_bank": [],
                "tip": "'Aplazar la entrega' = to postpone submission."
            },
            {
                "turn_index": 1,
                "npc_es": "De acuerdo, el jueves a primera hora me viene bien si incluís las gráficas.",
                "npc_en": "Okay, Thursday first thing works for me if you include the charts.",
                "npc_ar": "حسناً، صباح الخميس الباكر يناسبني إذا أدرجتم الرسوم البيانية.",
                "mode": "construct",
                "prompt": "Confirm you will send the attached file tomorrow afternoon:",
                "options": [],
                "correct_answer": "Te envío el archivo adjunto mañana tarde",
                "word_bank": ["Te", "envío", "el", "archivo", "adjunto", "mañana", "tarde", "cepillo"],
                "tip": "'Archivo adjunto' = email attachment."
            },
            {
                "turn_index": 2,
                "npc_es": "Perfecto, te confirmo por escrito los acuerdos de hoy por correo.",
                "npc_en": "Perfect, I will confirm today's agreements in writing by email.",
                "npc_ar": "ممتاز، سأؤكد لك كتابياً اتفاقات اليوم عبر البريد الإلكتروني.",
                "mode": "choice",
                "prompt": "Thank her professionally:",
                "options": [
                    "Muchas gracias, Laura. Quedo atento a tu correo.",
                    "¡Salud y feliz cumpleaños!",
                    "El espejo se empañó con el vapor."
                ],
                "correct_answer": "Muchas gracias, Laura. Quedo atento a tu correo.",
                "word_bank": [],
                "tip": "'Quedo atento/a' is a polite, natural Spanish email/meeting closing."
            }
        ]
    },
    {
        "id": "dlg_work_2",
        "category_id": "work_university",
        "title": "University Office Hours",
        "cefr": "B1",
        "npc_name": "Prof. Navarro",
        "setting": "Despacho del profesor, Facultad de Economía",
        "turns": [
            {
                "turn_index": 0,
                "npc_es": "Adelante, pasa. ¿Tenías alguna duda sobre el seminario o la beca?",
                "npc_en": "Come in. Did you have a question about the seminar or the scholarship?",
                "npc_ar": "تفضل بالدخول. هل كان لديك استفسار حول الندوة أم المنحة الدراسية؟",
                "mode": "choice",
                "prompt": "Ask about applying for the fall master's scholarship:",
                "options": [
                    "Sí, profesor. Me gustaría solicitar una beca para el máster de otoño.",
                    "No, estoy buscando una zapatería económica.",
                    "Necesito una venda para el brazo."
                ],
                "correct_answer": "Sí, profesor. Me gustaría solicitar una beca para el máster de otoño.",
                "word_bank": [],
                "tip": "'Solicitar una beca' = to apply for a scholarship."
            },
            {
                "turn_index": 1,
                "npc_es": "Claro. El plazo cierra el día treinta. Necesitarás tu currículum y una carta de motivación.",
                "npc_en": "Sure. The deadline closes on the thirtieth. You will need your resume and a motivation letter.",
                "npc_ar": "بالتأكيد. يُغلق الموعد النهائي يوم الثلاثين. ستحتاج سيرتك الذاتية ورسالة الدوافع.",
                "mode": "construct",
                "prompt": "Ask where you can get the official form:",
                "options": [],
                "correct_answer": "¿Dónde se tramita la solicitud oficial?",
                "word_bank": ["¿Dónde", "se", "tramita", "la", "solicitud", "oficial?", "cena", "playa"],
                "tip": "'Tramitar una solicitud' = to process/submit an official application."
            },
            {
                "turn_index": 2,
                "npc_es": "En la secretaría del campus o en la web de la facultad. Si quieres, reviso tu borrador antes.",
                "npc_en": "At the campus registrar's office or on the faculty website. If you want, I can review your draft beforehand.",
                "npc_ar": "في سكرتارية الحرم الجامعي أو على موقع الكلية. إذا أردت، أراجع مسودتك قبل التقديم.",
                "mode": "choice",
                "prompt": "Express gratitude warmly:",
                "options": [
                    "Agradezco muchísimo su ayuda, profesor. Se lo envío esta semana.",
                    "Quiero cambiar esta talla por la mediana.",
                    "El vuelo sale del andén cuatro."
                ],
                "correct_answer": "Agradezco muchísimo su ayuda, profesor. Se lo envío esta semana.",
                "word_bank": [],
                "tip": "'Agradezco muchísimo...' shows sincere academic respect."
            }
        ]
    },
]
