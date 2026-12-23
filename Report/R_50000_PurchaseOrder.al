report 50000 "Purchase Order"
{
    Caption = 'Purchase Order Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/PurchaseOrder.rdl';


    dataset
    {
        dataitem(PurchHeader; "Purchase Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Buy-from Vendor No.";

            //Tyagi - company 
            column(CompanyLogo; CompanyInfo.Picture) { }
            column(CompanyName; CompanyInfo.Name) { }
            column(CompanyAddress; CompanyAddr) { }
            column(CompanyPhone; CompanyInfo."Phone No.") { }
            column(CompanyPAN; CompanyInfo."P.A.N. No.") { }
            column(CompanyCIN; CompanyInfo."Registration No.") { }
            column(CompanyGSTNo; CompanyInfo."GST Registration No.") { }

            //Tyagi - PO
            column(PONo; "No.") { }
            column(Revision; RevisionTxt) { }
            column(ShipToAddress; ShipToAddr) { }
            column(BillToAddress; CompanyAddr) { }
            column(VendorAddress; VendorAddr) { }
            column(CurrencyCodeTxt; CurrencyTxt) { }
            column(VendorNo; "Buy-from Vendor No.") { }
            column(VendorPhoneEmail; VendorContact) { }
            column(OrderDateTxt; OrderDateText) { }
            column(BuyerName; Purchaser.Name) { }
            column(BuyerPhoneEmail; Purchaser."E-Mail") { }
            column(PaymentTerms; "Payment Terms Code") { }
            column(ShipVia; ShipViaTxt) { }
            column(FOB; FOBTxt) { }
            column(Remarks; RemarksTxt) { }
            column(BankDetails; BankTxt) { }
            column(TotalTaxTxt; TaxTotalTxt) { }
            column(TotalTaxInWords; TaxWordsTxt) { }
            column(TotalAmountTxt; AmountTotalTxt) { }
            column(TotalAmountInWords; AmountWordsTxt) { }

            dataitem(PurchLine; "Purchase Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");

                column(ItemSrNo; SrNoTxt) { }
                column(PartDescription; DescTxt) { }
                column(LineComment; LineCommentTxt) { }
                column(HSNTxt; HSNTxt) { }
                column(ArriveByTxt; ArriveByTxt) { }
                column(QuantityTxt; QtyTxt) { }
                column(UnitTxt; UnitTxt) { }
                column(UnitPriceTxt; PriceTxt) { }
                column(LineTotalTxt; LineAmtTxt) { }
                column(LineTaxTxt; LineTaxTxt) { }

                trigger OnAfterGetRecord()
                begin
                    ClearLineVars();

                    if (Type = Type::" ") and (Description = '') then
                        CurrReport.Skip();

                    // //Tyagi - 
                    // if Type = Type::" " then begin
                    //     LineCommentTxt := Description;
                    //     AddUsedHeight();
                    //     exit;
                    // end;

                    SrNo += 1;
                    SrNoTxt := Format(SrNo);
                    DescTxt := "No." + '   ' + Description;
                    if "Description 2" <> '' then
                        DescTxt += NewLine + "Description 2";
                    //

                    CommentLine.Reset();
                    CommentLine.SetRange("Document Type", "Document Type");
                    CommentLine.SetRange("No.", "Document No.");
                    CommentLine.SetRange("Document Line No.", "Line No.");
                    if CommentLine.FindSet() then
                        repeat
                            AddLine(LineCommentTxt, CommentLine.Comment);
                        until CommentLine.Next() = 0;

                    HSNTxt := "HSN/SAC Code";
                    UnitTxt := "Unit of Measure Code";
                    ArriveByTxt := FormatDate("Expected Receipt Date");
                    QtyTxt := Format(Quantity, 0, '<Precision,0:5><Integer><Decimals>');
                    PriceTxt := FormatAmt("Direct Unit Cost");
                    LineAmtTxt := FormatAmt("Line Amount");
                    LineTaxTxt := FormatAmt(GetGSTAmount(PurchLine));
                    AddUsedHeight();
                end;
            }

            //Tyagi 
            dataitem(PadRows; Integer)
            {
                DataItemTableView = sorting(Number);
                column(PadNumber; Number) { }

                trigger OnPreDataItem()
                VAR
                    FreeRows: Decimal;
                begin
                    FreeRows := Round((MinRows * 0.2275 - UsedHeight) / 0.2275, 1, '<');
                    if FreeRows < 0 then
                        FreeRows := 0;
                    PadCount := FreeRows;
                    SetRange(Number, 1, PadCount);
                end;

                trigger OnAfterGetRecord()
                begin
                    ClearLineVars();
                end;
            }

            trigger OnAfterGetRecord()
            var
                Vendor: Record Vendor;
                Currency: Record Currency;
                ShipMethod: Record "Shipment Method";
                TransMethod: Record "Transport Method";
                Line: Record "Purchase Line";
                CurrDesc: Text;
                LineTotal: Decimal;
                TaxTotal: Decimal;
            begin
                SrNo := 0;
                UsedHeight := 0;
                CalcFields("No. of Archived Versions");
                RevisionTxt := Format("No. of Archived Versions");
                OrderDateText := FormatDate("Order Date");

                //Tyagi - vendor address
                VendorAddr := '';
                AddLine(VendorAddr, "Buy-from Vendor Name");
                AddLine(VendorAddr, "Buy-from Address");
                AddLine(VendorAddr, "Buy-from Address 2");
                AddLine(VendorAddr, "Buy-from City");
                AddLine(VendorAddr, "Buy-from County" + ' ' + "Buy-from Post Code");
                AddLine(VendorAddr, GetCountry("Buy-from Country/Region Code"));

                //Tyagi - ship to address
                ShipToAddr := '';
                AddLine(ShipToAddr, "Ship-to Name");
                AddLine(ShipToAddr, "Ship-to Name 2");
                AddLine(ShipToAddr, "Ship-to Address");
                AddLine(ShipToAddr, "Ship-to Address 2");
                AddLine(ShipToAddr, "Ship-to City" + ' ' + "Ship-to County" + ' ' + "Ship-to Post Code");
                AddLine(ShipToAddr, GetCountry("Ship-to Country/Region Code"));

                //vendor phone aur email
                VendorContact := '';
                if Vendor.Get("Buy-from Vendor No.") then begin
                    VendorContact := Vendor."Phone No.";
                    if Vendor."E-Mail" <> '' then begin
                        if VendorContact <> '' then
                            VendorContact += ' / ';
                        VendorContact += Vendor."E-Mail";
                    end;
                end;

                //buyer
                if not Purchaser.Get("Purchaser Code") then
                    Clear(Purchaser);

                //Tyagi - currency
                if "Currency Code" = '' then
                    CurrencyTxt := GLSetup."LCY Code"
                else
                    CurrencyTxt := "Currency Code";
                CurrDesc := CurrencyTxt;
                if Currency.Get(CurrencyTxt) then
                    if Currency.Description <> '' then
                        CurrDesc := Currency.Description;

                //ship via aur F.O.B
                ShipViaTxt := '';
                if TransMethod.Get("Transport Method") then
                    ShipViaTxt := TransMethod.Description;
                FOBTxt := '';
                if ShipMethod.Get("Shipment Method Code") then
                    FOBTxt := ShipMethod.Description;

                // //Tyagi - remarks = PO ke header comments
                // RemarksTxt := '';
                // CommentLine.Reset();
                // CommentLine.SetRange("Document Type", "Document Type");
                // CommentLine.SetRange("No.", "No.");
                // CommentLine.SetRange("Document Line No.", 0);
                // if CommentLine.FindSet() then
                //     repeat
                //         AddLine(RemarksTxt, CommentLine.Comment);
                //     until CommentLine.Next() = 0;
                TermsCondtion.Reset();
                RemarksTxt := '';
                TermsCondtion.Reset();
                TermsCondtion.SetRange(Code, PurchHeader."Terms & Conditions");
                TermsCondtion.SetFilter("Line No.", '<>%1', 0);
                if TermsCondtion.FindSet() then
                    repeat
                        AddLine(RemarksTxt, TermsCondtion.Description);
                    until TermsCondtion.Next() = 0;

                //Tyagi - total nikalna hai
                Line.SetRange("Document Type", "Document Type");
                Line.SetRange("Document No.", "No.");
                // PadCount := MinRows - Line.Count();
                // if PadCount < 0 then
                //     PadCount := 0;

                Line.SetFilter(Type, '<>%1', Line.Type::" ");
                if Line.FindSet() then
                    repeat
                        LineTotal += Line."Line Amount";
                        TaxTotal += GetGSTAmount(Line);
                    until Line.Next() = 0;

                TaxTotalTxt := '';
                TaxWordsTxt := '';
                if TaxTotal <> 0 then begin
                    TaxTotalTxt := FormatAmt(TaxTotal);
                    TaxWordsTxt := AmountInWords(TaxTotal, CurrDesc);
                end;
                AmountTotalTxt := FormatAmt(LineTotal + TaxTotal);
                AmountWordsTxt := AmountInWords(LineTotal + TaxTotal, CurrDesc);
                //bank details
                if VendorRec.Get(PurchHeader."Pay-to Vendor No.") then;
                VendorBankAccount.Reset();
                VendorBankAccount.SetRange(Code, VendorRec."Preferred Bank Account Code");
                if VendorBankAccount.FindFirst() then
                    if VendorBankAccount.Name <> '' then
                        AddLine(BankTxt, 'Bank Name : ' + VendorBankAccount."Name");
                if VendorBankAccount."Bank Account No." <> '' then
                    AddLine(BankTxt, 'A/c No. : ' + VendorBankAccount."Bank Account No.");
                if VendorBankAccount."Bank Branch No." <> '' then
                    AddLine(BankTxt, 'Branch No. : ' + VendorBankAccount."Bank Branch No.");
            end;

        }
    }



    trigger OnPreReport()
    var
        State: Record State;
        StateTxt: Text;
    begin
        NewLine[1] := 13;
        NewLine[2] := 10;
        MinRows := 15;  //Tyagi -

        GLSetup.Get();
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);

        //Tyagi - company address 
        AddLine(CompanyAddr, CompanyInfo.Address);
        AddLine(CompanyAddr, CompanyInfo."Address 2");
        AddLine(CompanyAddr, CompanyInfo.City + ' ' + CompanyInfo."Post Code");
        if State.Get(CompanyInfo."State Code") then
            StateTxt := State.Description;
        if GetCountry(CompanyInfo."Country/Region Code") <> '' then begin
            if StateTxt <> '' then
                StateTxt += ', ';
            StateTxt += GetCountry(CompanyInfo."Country/Region Code");
        end;
        AddLine(CompanyAddr, StateTxt);


    end;

    var
        UsedHeight: Decimal;
        VendorBankAccount: Record "Vendor Bank Account";
        VendorRec: Record Vendor;
        LineCommentTxt: Text;
        TermsCondtion: Record "Terms & Conditions Master";
        CompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        Purchaser: Record "Salesperson/Purchaser";
        CommentLine: Record "Purch. Comment Line";
        NewLine: Text[2];
        MinRows: Integer;
        PadCount: Integer;
        SrNo: Integer;
        CompanyAddr: Text;
        ShipToAddr: Text;
        VendorAddr: Text;
        VendorContact: Text;
        RevisionTxt: Text;
        OrderDateText: Text;
        CurrencyTxt: Text;
        ShipViaTxt: Text;
        FOBTxt: Text;
        RemarksTxt: Text;
        BankTxt: Text;
        TaxTotalTxt: Text;
        TaxWordsTxt: Text;
        AmountTotalTxt: Text;
        AmountWordsTxt: Text;
        SrNoTxt: Text;
        DescTxt: Text;
        HSNTxt: Text;
        ArriveByTxt: Text;
        QtyTxt: Text;
        UnitTxt: Text;
        PriceTxt: Text;
        LineAmtTxt: Text;
        LineTaxTxt: Text;

    local procedure TextLines(Txt: Text): Integer
    var
        Part: Text;
        Total: Integer;
    begin
        if Txt = '' then
            exit(0);
        foreach Part in Txt.Split(NewLine) do
            Total += (StrLen(Part) - 1) div 38 + 1;
        exit(Total);
    end;

    local procedure AddUsedHeight()
    var
        LineHeight: Decimal;
    begin
        LineHeight := (TextLines(DescTxt) + TextLines(LineCommentTxt)) * 0.145 + 0.03;
        if LineHeight < 0.2275 then
            LineHeight := 0.2275;
        UsedHeight += LineHeight;
    end;

    local procedure ClearLineVars()
    begin
        SrNoTxt := '';
        DescTxt := '';
        HSNTxt := '';
        ArriveByTxt := '';
        QtyTxt := '';
        UnitTxt := '';
        PriceTxt := '';
        LineAmtTxt := '';
        LineTaxTxt := '';
        LineCommentTxt := '';
    end;

    local procedure AddLine(var Txt: Text; NewTxt: Text)
    begin
        NewTxt := DelChr(NewTxt, '<>', ' ');
        if NewTxt = '' then
            exit;
        if Txt <> '' then
            Txt += NewLine;
        Txt += NewTxt;
    end;

    local procedure GetCountry(CountryCode: Code[10]): Text
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CountryCode) then
            exit(Country.Name);
        exit('');
    end;

    local procedure FormatDate(D: Date): Text
    begin
        if D = 0D then
            exit('');
        exit(UpperCase(Format(D, 0, '<Day,2>-<Month Text,3>-<Year4>')));
    end;

    local procedure FormatAmt(Amt: Decimal): Text
    begin
        exit(Format(Amt, 0, '<Precision,2:2><Sign><Integer><Decimals>'));  //2050.00
    end;

    //Tyagi - line ka GST amount 
    local procedure GetGSTAmount(PL: Record "Purchase Line"): Decimal
    var
        TaxValue: Record "Tax Transaction Value";
        GSTSetup: Record "GST Setup";
        Amt: Decimal;
    begin
        if not GSTSetup.Get() then
            exit(0);
        TaxValue.SetRange("Tax Record ID", PL.RecordId);
        TaxValue.SetRange("Tax Type", GSTSetup."GST Tax Type");
        TaxValue.SetRange("Value Type", TaxValue."Value Type"::COMPONENT);
        TaxValue.SetFilter(Percent, '<>%1', 0);
        if TaxValue.FindSet() then
            repeat
                Amt += TaxValue.Amount;
            until TaxValue.Next() = 0;
        exit(Round(Amt, 0.01));
    end;

    //Tyagi - amount ko words
    local procedure AmountInWords(Amt: Decimal; CurrDesc: Text): Text
    var
        WholePart: BigInteger;
        DecPart: BigInteger;
        Res: Text;
    begin
        Amt := Round(Abs(Amt), 0.01);
        WholePart := Round(Amt, 1, '<');
        DecPart := Round((Amt - WholePart) * 100, 1);

        Res := CurrDesc + ' ' + NumToWords(WholePart);
        if DecPart <> 0 then
            Res += ' And ' + NumToWords(DecPart);
        exit(Res);
    end;

    local procedure NumToWords(Num: BigInteger): Text
    var
        Res: Text;
    begin
        if Num = 0 then
            exit('Zero');
        Res := Words(Num);
        while StrPos(Res, '  ') > 0 do
            Res := Res.Replace('  ', ' ');
        exit(DelChr(Res, '<>', ' '));
    end;

    local procedure Words(Num: BigInteger): Text
    begin
        if Num >= 1000000000 then
            exit(Words(Num div 1000000000) + ' Billion ' + Words(Num mod 1000000000));
        if Num >= 1000000 then
            exit(Words(Num div 1000000) + ' Million ' + Words(Num mod 1000000));
        if Num >= 1000 then
            exit(Words(Num div 1000) + ' Thousand ' + Words(Num mod 1000));
        if Num >= 100 then
            exit(Words(Num div 100) + ' Hundred ' + Words(Num mod 100));
        if Num >= 20 then
            exit(TensWord(Num div 10) + ' ' + Words(Num mod 10));
        exit(OnesWord(Num));
    end;

    local procedure OnesWord(Num: BigInteger): Text
    begin
        case Num of
            1:
                exit('One');
            2:
                exit('Two');
            3:
                exit('Three');
            4:
                exit('Four');
            5:
                exit('Five');
            6:
                exit('Six');
            7:
                exit('Seven');
            8:
                exit('Eight');
            9:
                exit('Nine');
            10:
                exit('Ten');
            11:
                exit('Eleven');
            12:
                exit('Twelve');
            13:
                exit('Thirteen');
            14:
                exit('Fourteen');
            15:
                exit('Fifteen');
            16:
                exit('Sixteen');
            17:
                exit('Seventeen');
            18:
                exit('Eighteen');
            19:
                exit('Nineteen');
        end;
        exit('');
    end;

    local procedure TensWord(Num: BigInteger): Text
    begin
        case Num of
            2:
                exit('Twenty');
            3:
                exit('Thirty');
            4:
                exit('Forty');
            5:
                exit('Fifty');
            6:
                exit('Sixty');
            7:
                exit('Seventy');
            8:
                exit('Eighty');
            9:
                exit('Ninety');
        end;
        exit('');
    end;
}
