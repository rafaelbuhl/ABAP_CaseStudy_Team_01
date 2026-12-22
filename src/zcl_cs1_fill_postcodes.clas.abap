CLASS zcl_cs1_fill_postcodes DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS fill_postcodes
      RETURNING VALUE(rv_count) TYPE i.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs1_fill_postcodes IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA(lv_inserted) = fill_postcodes( ).
    out->write(
    |{ lv_inserted } { 'Postleitzahlen erfolgreich in ZCS01_POSTCODES gespeichert.'(001) }| ).


  ENDMETHOD.

  METHOD fill_postcodes.

    TYPES tt_postcodes TYPE HASHED TABLE OF zcs01_postcodes WITH UNIQUE KEY country postcode.

    DATA(lt_postcodes) = VALUE tt_postcodes(
      " --- 1. Raum Fulda & Osthessen (Umgebung) ---
      ( country = 'DE' postcode = '36037' city = 'Fulda'(001) )
      ( country = 'DE' postcode = '36039' city = 'Fulda'(001) )
      ( country = 'DE' postcode = '36041' city = 'Fulda'(001) )
      ( country = 'DE' postcode = '36043' city = 'Fulda'(001) )
      ( country = 'DE' postcode = '36088' city = 'Hünfeld'(002) )
      ( country = 'DE' postcode = '36093' city = 'Künzell'(003) )
      ( country = 'DE' postcode = '36100' city = 'Petersberg'(004) )
      ( country = 'DE' postcode = '36103' city = 'Flieden'(005) )
      ( country = 'DE' postcode = '36110' city = 'Schlitz'(006) )
      ( country = 'DE' postcode = '36115' city = 'Ehrenberg (Rhön)'(007) )
      ( country = 'DE' postcode = '36119' city = 'Neuhof'(008) )
      ( country = 'DE' postcode = '36124' city = 'Eichenzell'(009) )
      ( country = 'DE' postcode = '36129' city = 'Gersfeld (Rhön)'(010) )
      ( country = 'DE' postcode = '36132' city = 'Eiterfeld'(011) )
      ( country = 'DE' postcode = '36137' city = 'Großenlüder'(012) )
      ( country = 'DE' postcode = '36142' city = 'Tann (Rhön)'(013) )
      ( country = 'DE' postcode = '36145' city = 'Hofbieber'(014) )
      ( country = 'DE' postcode = '36148' city = 'Kalbach'(015) )
      ( country = 'DE' postcode = '36151' city = 'Burghaun'(016) )
      ( country = 'DE' postcode = '36154' city = 'Hosenfeld'(017) )
      ( country = 'DE' postcode = '36157' city = 'Ebersburg'(018) )
      ( country = 'DE' postcode = '36160' city = 'Dipperz'(019) )
      ( country = 'DE' postcode = '36163' city = 'Poppenhausen (Wasserkuppe)'(020) )
      ( country = 'DE' postcode = '36166' city = 'Haunetal'(021) )
      ( country = 'DE' postcode = '36167' city = 'Nüsttal'(022) )
      ( country = 'DE' postcode = '36169' city = 'Rasdorf'(023) )
      ( country = 'DE' postcode = '36179' city = 'Bebra'(024) )
      ( country = 'DE' postcode = '36199' city = 'Rotenburg an der Fulda'(025) )
      ( country = 'DE' postcode = '36208' city = 'Wildeck'(026) )
      ( country = 'DE' postcode = '36211' city = 'Alheim'(027) )
      ( country = 'DE' postcode = '36214' city = 'Nentershausen'(028) )
      ( country = 'DE' postcode = '36217' city = 'Ronshausen'(029) )
      ( country = 'DE' postcode = '36219' city = 'Cornberg'(030) )
      ( country = 'DE' postcode = '36251' city = 'Bad Hersfeld'(031) )
      ( country = 'DE' postcode = '36266' city = 'Heringen (Werra)'(032) )
      ( country = 'DE' postcode = '36269' city = 'Philippsthal (Werra)'(033) )
      ( country = 'DE' postcode = '36272' city = 'Niederaula'(034) )
      ( country = 'DE' postcode = '36275' city = 'Kirchheim'(035) )
      ( country = 'DE' postcode = '36277' city = 'Schenklengsfeld'(036) )
      ( country = 'DE' postcode = '36280' city = 'Oberaula'(037) )
      ( country = 'DE' postcode = '36282' city = 'Hauneck'(038) )
      ( country = 'DE' postcode = '36284' city = 'Hohenroda'(039) )
      ( country = 'DE' postcode = '36286' city = 'Neuenstein'(040) )
      ( country = 'DE' postcode = '36287' city = 'Breitenbach am Herzberg'(041) )
      ( country = 'DE' postcode = '36289' city = 'Friedewald'(042) )
      ( country = 'DE' postcode = '36304' city = 'Alsfeld'(043) )
      ( country = 'DE' postcode = '36320' city = 'Kirtorf'(044) )
      ( country = 'DE' postcode = '36323' city = 'Grebenau'(045) )
      ( country = 'DE' postcode = '36325' city = 'Feldatal'(046) )
      ( country = 'DE' postcode = '36326' city = 'Antrifttal'(047) )
      ( country = 'DE' postcode = '36329' city = 'Romrod'(048) )
      ( country = 'DE' postcode = '36341' city = 'Lauterbach (Hessen)'(049) )
      ( country = 'DE' postcode = '36355' city = 'Grebenhain'(050) )
      ( country = 'DE' postcode = '36358' city = 'Herbstein'(051) )
      ( country = 'DE' postcode = '36364' city = 'Bad Salzschlirf'(052) )
      ( country = 'DE' postcode = '36367' city = 'Wartenberg'(053) )
      ( country = 'DE' postcode = '36369' city = 'Lautertal (Vogelsberg)'(054) )
      ( country = 'DE' postcode = '36381' city = 'Schlüchtern'(055) )
      ( country = 'DE' postcode = '36391' city = 'Sinntal'(056) )
      ( country = 'DE' postcode = '36396' city = 'Steinau an der Straße'(057) )
      ( country = 'DE' postcode = '36399' city = 'Freiensteinau'(058) )
      ( country = 'DE' postcode = '36404' city = 'Vacha'(059) )
      ( country = 'DE' postcode = '36414' city = 'Unterbreizbach'(060) )
      ( country = 'DE' postcode = '36419' city = 'Geisa'(061) )
      ( country = 'DE' postcode = '36433' city = 'Bad Salzungen'(062) )
      ( country = 'DE' postcode = '36452' city = 'Kaltennordheim'(063) )
      ( country = 'DE' postcode = '63628' city = 'Bad Soden-Salmünster'(064) )
      ( country = 'DE' postcode = '63633' city = 'Birstein'(065) )
      ( country = 'DE' postcode = '63636' city = 'Brachttal'(066) )
      ( country = 'DE' postcode = '63637' city = 'Jossgrund'(067) )
      ( country = 'DE' postcode = '63639' city = 'Flörsbachtal'(068) )
      ( country = 'DE' postcode = '97645' city = 'Ostheim vor der Rhön'(069) )
      ( country = 'DE' postcode = '97647' city = 'Nordheim vor der Rhön'(070) )
      ( country = 'DE' postcode = '97650' city = 'Fladungen'(071) )
      ( country = 'DE' postcode = '97653' city = 'Bischofsheim in der Rhön'(072) )
      ( country = 'DE' postcode = '97656' city = 'Oberelsbach'(073) )
      ( country = 'DE' postcode = '97657' city = 'Sandberg'(074) )
      ( country = 'DE' postcode = '97769' city = 'Bad Brückenau'(075) )
      ( country = 'DE' postcode = '97772' city = 'Wildflecken'(076) )
      ( country = 'DE' postcode = '97775' city = 'Burkardroth'(077) )
      ( country = 'DE' postcode = '97776' city = 'Zeitlofs'(078) )
      ( country = 'DE' postcode = '97779' city = 'Geroda'(079) )
      ( country = 'DE' postcode = '97786' city = 'Motten'(080) )
      ( country = 'DE' postcode = '97789' city = 'Oberleichtersbach'(081) )
      ( country = 'DE' postcode = '97792' city = 'Riedenberg'(082) )

      " --- 2. Alle 16 Landeshauptstädte ---
      ( country = 'DE' postcode = '10115' city = 'Berlin'(083) )
      ( country = 'DE' postcode = '10117' city = 'Berlin'(083) )
      ( country = 'DE' postcode = '10178' city = 'Berlin'(083) )
      ( country = 'DE' postcode = '10557' city = 'Berlin'(083) )
      ( country = 'DE' postcode = '10785' city = 'Berlin'(083) )
      ( country = 'DE' postcode = '14467' city = 'Potsdam'(084) )
      ( country = 'DE' postcode = '14469' city = 'Potsdam'(084) )
      ( country = 'DE' postcode = '19053' city = 'Schwerin'(085) )
      ( country = 'DE' postcode = '19055' city = 'Schwerin'(085) )
      ( country = 'DE' postcode = '20095' city = 'Hamburg'(086) )
      ( country = 'DE' postcode = '20099' city = 'Hamburg'(086) )
      ( country = 'DE' postcode = '20354' city = 'Hamburg'(086) )
      ( country = 'DE' postcode = '20457' city = 'Hamburg'(086) )
      ( country = 'DE' postcode = '24103' city = 'Kiel'(087) )
      ( country = 'DE' postcode = '24105' city = 'Kiel'(087) )
      ( country = 'DE' postcode = '28195' city = 'Bremen'(088) )
      ( country = 'DE' postcode = '28199' city = 'Bremen'(088) )
      ( country = 'DE' postcode = '30159' city = 'Hannover'(089) )
      ( country = 'DE' postcode = '30161' city = 'Hannover'(089) )
      ( country = 'DE' postcode = '39104' city = 'Magdeburg'(090) )
      ( country = 'DE' postcode = '39106' city = 'Magdeburg'(090) )
      ( country = 'DE' postcode = '40213' city = 'Düsseldorf'(091) )
      ( country = 'DE' postcode = '40215' city = 'Düsseldorf'(091) )
      ( country = 'DE' postcode = '55116' city = 'Mainz'(092) )
      ( country = 'DE' postcode = '55118' city = 'Mainz'(092) )
      ( country = 'DE' postcode = '65183' city = 'Wiesbaden'(093) )
      ( country = 'DE' postcode = '65185' city = 'Wiesbaden'(093) )
      ( country = 'DE' postcode = '66111' city = 'Saarbrücken'(094) )
      ( country = 'DE' postcode = '66113' city = 'Saarbrücken'(094) )
      ( country = 'DE' postcode = '70173' city = 'Stuttgart'(095) )
      ( country = 'DE' postcode = '70174' city = 'Stuttgart'(095) )
      ( country = 'DE' postcode = '80331' city = 'München'(096) )
      ( country = 'DE' postcode = '80333' city = 'München'(096) )
      ( country = 'DE' postcode = '80335' city = 'München'(096) )
      ( country = 'DE' postcode = '80539' city = 'München'(096) )
      ( country = 'DE' postcode = '01067' city = 'Dresden'(097) )
      ( country = 'DE' postcode = '01069' city = 'Dresden'(097) )
      ( country = 'DE' postcode = '99084' city = 'Erfurt'(098) )
      ( country = 'DE' postcode = '99085' city = 'Erfurt'(098) )

      " --- 3. Hessen & Rhein-Main-Gebiet ---
      ( country = 'DE' postcode = '60311' city = 'Frankfurt am Main'(099) )
      ( country = 'DE' postcode = '60313' city = 'Frankfurt am Main'(099) )
      ( country = 'DE' postcode = '60329' city = 'Frankfurt am Main'(099) )
      ( country = 'DE' postcode = '60594' city = 'Frankfurt am Main'(099) )
      ( country = 'DE' postcode = '34117' city = 'Kassel'(100) )
      ( country = 'DE' postcode = '34119' city = 'Kassel'(100) )
      ( country = 'DE' postcode = '64283' city = 'Darmstadt'(101) )
      ( country = 'DE' postcode = '64285' city = 'Darmstadt'(101) )
      ( country = 'DE' postcode = '63065' city = 'Offenbach am Main'(102) )
      ( country = 'DE' postcode = '63450' city = 'Hanau'(103) )
      ( country = 'DE' postcode = '35390' city = 'Gießen'(104) )
      ( country = 'DE' postcode = '35037' city = 'Marburg'(105) )
      ( country = 'DE' postcode = '35578' city = 'Wetzlar'(106) )
      ( country = 'DE' postcode = '61348' city = 'Bad Homburg v. d. Höhe'(107) )
      ( country = 'DE' postcode = '65428' city = 'Rüsselsheim am Main'(108) )
      ( country = 'DE' postcode = '65549' city = 'Limburg an der Lahn'(109) )
      ( country = 'DE' postcode = '61169' city = 'Friedberg (Hessen)'(110) )
      ( country = 'DE' postcode = '64625' city = 'Bensheim'(111) )
      ( country = 'DE' postcode = '63571' city = 'Gelnhausen'(112) )
      ( country = 'DE' postcode = '36205' city = 'Sontra'(113) )

      " --- 4. Nordrhein-Westfalen ---
      ( country = 'DE' postcode = '50667' city = 'Köln'(114) )
      ( country = 'DE' postcode = '50668' city = 'Köln'(114) )
      ( country = 'DE' postcode = '50674' city = 'Köln'(114) )
      ( country = 'DE' postcode = '44135' city = 'Dortmund'(115) )
      ( country = 'DE' postcode = '44137' city = 'Dortmund'(115) )
      ( country = 'DE' postcode = '45127' city = 'Essen'(116) )
      ( country = 'DE' postcode = '45128' city = 'Essen'(116) )
      ( country = 'DE' postcode = '47051' city = 'Duisburg'(117) )
      ( country = 'DE' postcode = '44787' city = 'Bochum'(118) )
      ( country = 'DE' postcode = '42103' city = 'Wuppertal'(119) )
      ( country = 'DE' postcode = '33602' city = 'Bielefeld'(120) )
      ( country = 'DE' postcode = '53111' city = 'Bonn'(121) )
      ( country = 'DE' postcode = '53113' city = 'Bonn'(121) )
      ( country = 'DE' postcode = '48143' city = 'Münster'(122) )
      ( country = 'DE' postcode = '45879' city = 'Gelsenkirchen'(123) )
      ( country = 'DE' postcode = '52062' city = 'Aachen'(124) )
      ( country = 'DE' postcode = '41061' city = 'Mönchengladbach'(125) )
      ( country = 'DE' postcode = '47798' city = 'Krefeld'(126) )
      ( country = 'DE' postcode = '46045' city = 'Oberhausen'(127) )
      ( country = 'DE' postcode = '58095' city = 'Hagen'(128) )
      ( country = 'DE' postcode = '59065' city = 'Hamm'(129) )
      ( country = 'DE' postcode = '45468' city = 'Mülheim an der Ruhr'(130) )
      ( country = 'DE' postcode = '51373' city = 'Leverkusen'(131) )
      ( country = 'DE' postcode = '42651' city = 'Solingen'(132) )
      ( country = 'DE' postcode = '44623' city = 'Herne'(133) )
      ( country = 'DE' postcode = '41460' city = 'Neuss'(134) )
      ( country = 'DE' postcode = '33098' city = 'Paderborn'(135) )
      ( country = 'DE' postcode = '57072' city = 'Siegen'(136) )

      " --- 5. Baden-Württemberg ---
      ( country = 'DE' postcode = '68159' city = 'Mannheim'(137) )
      ( country = 'DE' postcode = '68161' city = 'Mannheim'(137) )
      ( country = 'DE' postcode = '76133' city = 'Karlsruhe'(138) )
      ( country = 'DE' postcode = '76135' city = 'Karlsruhe'(138) )
      ( country = 'DE' postcode = '79098' city = 'Freiburg im Breisgau'(139) )
      ( country = 'DE' postcode = '69115' city = 'Heidelberg'(140) )
      ( country = 'DE' postcode = '74072' city = 'Heilbronn'(141) )
      ( country = 'DE' postcode = '89073' city = 'Ulm'(142) )
      ( country = 'DE' postcode = '75172' city = 'Pforzheim'(143) )
      ( country = 'DE' postcode = '72764' city = 'Reutlingen'(144) )
      ( country = 'DE' postcode = '73728' city = 'Esslingen am Neckar'(145) )
      ( country = 'DE' postcode = '71638' city = 'Ludwigsburg'(146) )
      ( country = 'DE' postcode = '72070' city = 'Tübingen'(147) )
      ( country = 'DE' postcode = '78462' city = 'Konstanz'(148) )
      ( country = 'DE' postcode = '69190' city = 'Walldorf'(149) )

      " --- 6. Bayern ---
      ( country = 'DE' postcode = '90402' city = 'Nürnberg'(150) )
      ( country = 'DE' postcode = '90403' city = 'Nürnberg'(150) )
      ( country = 'DE' postcode = '86150' city = 'Augsburg'(151) )
      ( country = 'DE' postcode = '93047' city = 'Regensburg'(152) )
      ( country = 'DE' postcode = '85049' city = 'Ingolstadt'(153) )
      ( country = 'DE' postcode = '97070' city = 'Würzburg'(154) )
      ( country = 'DE' postcode = '90762' city = 'Fürth'(155) )
      ( country = 'DE' postcode = '91052' city = 'Erlangen'(156) )
      ( country = 'DE' postcode = '96047' city = 'Bamberg'(157) )
      ( country = 'DE' postcode = '95444' city = 'Bayreuth'(158) )
      ( country = 'DE' postcode = '84028' city = 'Landshut'(159) )
      ( country = 'DE' postcode = '63739' city = 'Aschaffenburg'(160) )
      ( country = 'DE' postcode = '87435' city = 'Kempten (Allgäu)'(161) )
      ( country = 'DE' postcode = '83022' city = 'Rosenheim'(162) )
      ( country = 'DE' postcode = '97421' city = 'Schweinfurt'(163) )
      ( country = 'DE' postcode = '94032' city = 'Passau'(164) )

      " --- 7. Norden (Niedersachsen, SH, MV, Bremen) ---
      ( country = 'DE' postcode = '38100' city = 'Braunschweig'(165) )
      ( country = 'DE' postcode = '26122' city = 'Oldenburg'(166) )
      ( country = 'DE' postcode = '49074' city = 'Osnabrück'(167) )
      ( country = 'DE' postcode = '38440' city = 'Wolfsburg'(168) )
      ( country = 'DE' postcode = '37073' city = 'Göttingen'(169) )
      ( country = 'DE' postcode = '38226' city = 'Salzgitter'(170) )
      ( country = 'DE' postcode = '31134' city = 'Hildesheim'(171) )
      ( country = 'DE' postcode = '27568' city = 'Bremerhaven'(172) )
      ( country = 'DE' postcode = '23552' city = 'Lübeck'(173) )
      ( country = 'DE' postcode = '24937' city = 'Flensburg'(174) )
      ( country = 'DE' postcode = '24534' city = 'Neumünster'(175) )
      ( country = 'DE' postcode = '22926' city = 'Ahrensburg'(176) )
      ( country = 'DE' postcode = '22941' city = 'Bargteheide'(177) )
      ( country = 'DE' postcode = '22946' city = 'Trittau'(178) )
      ( country = 'DE' postcode = '22949' city = 'Ammersbek'(179) )
      ( country = 'DE' postcode = '22959' city = 'Linau'(180) )
      ( country = 'DE' postcode = '22965' city = 'Todendorf'(181) )
      ( country = 'DE' postcode = '23843' city = 'Bad Oldesloe'(182) )
      ( country = 'DE' postcode = '23858' city = 'Reinfeld'(183) )
      ( country = 'DE' postcode = '23879' city = 'Mölln'(184) )
      ( country = 'DE' postcode = '18055' city = 'Rostock'(185) )
      ( country = 'DE' postcode = '17033' city = 'Neubrandenburg'(186) )
      ( country = 'DE' postcode = '18439' city = 'Stralsund'(187) )
      ( country = 'DE' postcode = '17489' city = 'Greifswald'(188) )

      " --- 8. Osten (Sachsen, Sachsen-Anhalt, Thüringen, Brandenburg) ---
      ( country = 'DE' postcode = '04109' city = 'Leipzig'(189) )
      ( country = 'DE' postcode = '04103' city = 'Leipzig'(189) )
      ( country = 'DE' postcode = '09111' city = 'Chemnitz'(190) )
      ( country = 'DE' postcode = '08056' city = 'Zwickau'(191) )
      ( country = 'DE' postcode = '06108' city = 'Halle (Saale)'(192) )
      ( country = 'DE' postcode = '06844' city = 'Dessau-Roßlau'(193) )
      ( country = 'DE' postcode = '07743' city = 'Jena'(194) )
      ( country = 'DE' postcode = '07545' city = 'Gera'(195) )
      ( country = 'DE' postcode = '99423' city = 'Weimar'(196) )
      ( country = 'DE' postcode = '99817' city = 'Eisenach'(197) )
      ( country = 'DE' postcode = '98527' city = 'Suhl'(198) )
      ( country = 'DE' postcode = '03046' city = 'Cottbus'(199) )
      ( country = 'DE' postcode = '14770' city = 'Brandenburg an der Havel'(200) )
      ( country = 'DE' postcode = '15230' city = 'Frankfurt (Oder)'(201) )
    ).

    " Alle bereits in ZCS01_CUSTOMERS vorhandenen deutschen PLZ/Städte ergänzen
    SELECT DISTINCT postcode, city
      FROM zcs01_customers
      WHERE country  = 'DE'
        AND postcode IS NOT INITIAL
        AND city     IS NOT INITIAL
      INTO TABLE @DATA(lt_from_cust).

    LOOP AT lt_from_cust INTO DATA(ls_cust).
      INSERT VALUE #( country  = 'DE'
                      postcode = ls_cust-postcode
                      city     = ls_cust-city ) INTO TABLE lt_postcodes.
    ENDLOOP.

    " Tabelle vor Import leeren
    DELETE FROM zcs01_postcodes.

    " Tabelle füllen
    MODIFY zcs01_postcodes FROM TABLE @lt_postcodes.
    rv_count = lines( lt_postcodes ).
  ENDMETHOD.

ENDCLASS.
