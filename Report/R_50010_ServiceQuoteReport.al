report 50010 "Service Quote Report"
{
    Caption = 'Service Quote Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/ServiceQuote.rdl';

    dataset
    {
        dataitem(ServiceHeader; "Service Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Quote));
            RequestFilterFields = "No.";

            column(CompPicture; CompInfo.Picture) { }
            column(CompName; CompInfo.Name) { }
            column(CompDetail; CompDetail) { }
            column(RemitDetail; RemitDetail) { }
            column(QuoteNo; "No.") { }
            column(QuoteDate; Format("Document Date", 0, '<Day,2>-<Month Text,3>-<Year,2>')) { }
            column(PONo; "Your Reference") { }
            column(OppNo; '') { } // Not available on Service Header
            column(CustNo; "Customer No.") { }
            column(BillName; "Bill-to Name") { }
            column(BillDetail; BillDetail) { }
            column(ShipName; "Ship-to Name") { }
            column(ShipDetail; ShipDetail) { }
            column(PaymentTerms; PaymentTerms.Description) { }
            column(Validity; '') { } // Not available on Service Header
            column(SalesPersonName; SalesPerson.Name) { }
            column(ContactName; "Contact Name") { }
            column(MobileNo; MobileNo) { }
            column(SpecialInstr; SpecialInstr) { }
            column(CurrencyTxt; CurrencyTxt) { }
            column(SubTotal; SubTotal) { }
            column(TotalTax; TotalTax) { }
            column(RoundOff; RoundOff) { }
            column(GrandTotal; GrandTotal) { }
            column(TotalInWords; AmountInWords(GrandTotal)) { }
            column(TaxInWords; AmountInWords(TotalTax)) { }
            column(TermsURL; TermsUrlTxt) { }

            dataitem(ServiceLine; "Service Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.") where(Type = filter(<> " "));

                column(SrNo; SrNo) { }
                column(PartDesc; "No." + ' ' + Description) { }
                column(HSNCode; "HSN/SAC Code") { }
                column(Qty; Quantity) { }
                column(CGSTPer; CGSTPer) { }
                column(SGSTPer; SGSTPer) { }
                column(IGSTPer; IGSTPer) { }
                column(UnitPrice; FinalPrice) { }
                column(LineAmt; FinalAmt) { }
                column(IsChild; IsChild) { }

                trigger OnAfterGetRecord()
                var
                    Amt: Decimal;
                begin
                    SrNo += 1;

                    FinalAmt := NetAmount(ServiceLine);
                    IsChild := IsChildLine(ServiceLine);

                    if ServiceLine."Parent Item" and (not IsChild) then
                        FinalAmt += ChildAmount(ServiceLine);

                    FinalPrice := 0;
                    if Quantity <> 0 then
                        FinalPrice := Round(FinalAmt / Quantity, GLSetup."Unit-Amount Rounding Precision");

                    GetGST(ServiceLine, 'CGST', CGSTPer, Amt);
                    GetGST(ServiceLine, 'SGST', SGSTPer, Amt);
                    if SGSTPer = 0 then
                        GetGST(ServiceLine, 'UTGST', SGSTPer, Amt);
                    GetGST(ServiceLine, 'IGST', IGSTPer, Amt);
                end;
            }

            trigger OnPreDataItem()
            begin
                if Count() > 1 then
                    Error('Please select only one Service Quote.');
            end;

            trigger OnAfterGetRecord()
            begin
                SrNo := 0;
                FillCompany();
                FillAddress();
                FillOtherInfo();
                CalcTotals();
            end;
        }
    }

    trigger OnPreReport()
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);
        GLSetup.Get();
        InitWords();
    end;

    var
        CompInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        PaymentTerms: Record "Payment Terms";
        SalesPerson: Record "Salesperson/Purchaser";
        CompDetail, RemitDetail, BillDetail, ShipDetail, SpecialInstr : Text;
        MobileNo, CurrencyTxt : Text;
        SrNo: Integer;
        FinalPrice, FinalAmt : Decimal;
        IsChild: Boolean;
        CGSTPer, SGSTPer, IGSTPer : Decimal;
        SubTotal, TotalTax, RoundOff, GrandTotal : Decimal;
        Ones: array[19] of Text;
        Tens: array[9] of Text;
        TermsUrlTxt: Label 'https://www.steris.com', Locked = true;

    local procedure AddLine(var FullText: Text; NewText: Text)
    var
        LF: Char;
    begin
        if NewText = '' then
            exit;
        LF := 10;
        if FullText <> '' then
            FullText += Format(LF);
        FullText += NewText;
    end;

    local procedure StateName(StateCode: Code[10]): Text
    var
        State: Record State;
    begin
        if State.Get(StateCode) then
            exit(State.Description);
    end;

    local procedure CountryName(CountryCode: Code[10]): Text
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CountryCode) then
            exit(Country.Name);
    end;

    local procedure FillCompany()
    begin
        CompDetail := '';
        AddLine(CompDetail, CompInfo.Address);
        AddLine(CompDetail, CompInfo."Address 2");
        AddLine(CompDetail, CompInfo.City + ' ' + CompInfo."Post Code");
        AddLine(CompDetail, StateName(CompInfo."State Code") + ', ' + CountryName(CompInfo."Country/Region Code"));
        AddLine(CompDetail, 'GSTIN : ' + CompInfo."GST Registration No.");
        AddLine(CompDetail, 'CIN : ' + CompInfo."Registration No.");
        AddLine(CompDetail, 'PAN : ' + CompInfo."P.A.N. No.");
        AddLine(CompDetail, 'PHONE : ' + CompInfo."Phone No.");

        RemitDetail := '';
        AddLine(RemitDetail, 'Account Name : ' + CompInfo.Name);
        AddLine(RemitDetail, 'Bank Name : ' + CompInfo."Bank Name");
        AddLine(RemitDetail, 'Account No. : ' + CompInfo."Bank Account No.");
        AddLine(RemitDetail, 'IFSC Code : ' + CompInfo."SWIFT Code");
        AddLine(RemitDetail, 'BRANCH : ' + CompInfo."Bank Branch No.");
    end;

    local procedure FillAddress()
    var
        Cust: Record Customer;
    begin
        if not Cust.Get(ServiceHeader."Bill-to Customer No.") then
            Clear(Cust);

        BillDetail := '';
        AddLine(BillDetail, ServiceHeader."Bill-to Address");
        AddLine(BillDetail, ServiceHeader."Bill-to Address 2");
        AddLine(BillDetail, ServiceHeader."Bill-to City" + ' ' + StateName(Cust."State Code"));
        AddLine(BillDetail, ServiceHeader."Bill-to Post Code" + ' ' + CountryName(ServiceHeader."Bill-to Country/Region Code"));
        AddLine(BillDetail, 'CIN No. :');
        AddLine(BillDetail, 'PAN No. : ' + Cust."P.A.N. No.");
        AddLine(BillDetail, 'GSTIN : ' + Cust."GST Registration No.");

        // Ship-to
        ShipDetail := '';
        AddLine(ShipDetail, ServiceHeader."Ship-to Address");
        AddLine(ShipDetail, ServiceHeader."Ship-to Address 2");
        AddLine(ShipDetail, ServiceHeader."Ship-to City" + ' ' + StateName(Cust."State Code"));
        AddLine(ShipDetail, ServiceHeader."Ship-to Post Code" + ' ' + CountryName(ServiceHeader."Ship-to Country/Region Code"));
        AddLine(ShipDetail, 'CIN No. :');
        AddLine(ShipDetail, 'PAN No. : ' + Cust."P.A.N. No.");
        AddLine(ShipDetail, 'GSTIN : ' + Cust."GST Registration No.");
    end;

    local procedure FillOtherInfo()
    var
        Contact: Record Contact;
        CommentLine: Record "Service Comment Line";
    begin
        if not PaymentTerms.Get(ServiceHeader."Payment Terms Code") then
            Clear(PaymentTerms);
        if not SalesPerson.Get(ServiceHeader."Salesperson Code") then
            Clear(SalesPerson);

        MobileNo := '';
        if Contact.Get(ServiceHeader."Contact No.") then
            MobileNo := Contact."Mobile Phone No.";

        CurrencyTxt := ServiceHeader."Currency Code";
        if CurrencyTxt = '' then
            CurrencyTxt := GLSetup."LCY Code";

        SpecialInstr := '';
        CommentLine.SetRange("Table Name", CommentLine."Table Name"::"Service Header");
        CommentLine.SetRange("Table Subtype", 0); // 0 = Quote
        CommentLine.SetRange("No.", ServiceHeader."No.");
        CommentLine.SetRange(Type, CommentLine.Type::General);
        CommentLine.SetRange("Table Line No.", 0);
        if CommentLine.FindSet() then
            repeat
                AddLine(SpecialInstr, CommentLine.Comment);
            until CommentLine.Next() = 0;
    end;

    local procedure CalcTotals()
    var
        Line: Record "Service Line";
        Per, Amt : Decimal;
        Component: Text;
        Components: List of [Text];
    begin
        SubTotal := 0;
        TotalTax := 0;
        Components.AddRange('CGST', 'SGST', 'UTGST', 'IGST');

        Line.SetRange("Document Type", ServiceHeader."Document Type");
        Line.SetRange("Document No.", ServiceHeader."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");
        if Line.FindSet() then
            repeat
                SubTotal += NetAmount(Line);
                foreach Component in Components do begin
                    GetGST(Line, Component, Per, Amt);
                    TotalTax += Amt;
                end;
            until Line.Next() = 0;

        GrandTotal := Round(SubTotal + TotalTax, 1);
        RoundOff := GrandTotal - (SubTotal + TotalTax);
    end;

    //Tyagi Begin
    local procedure NetAmount(Line: Record "Service Line"): Decimal
    begin
        exit(Line."Line Amount" - Line."Inv. Discount Amount");
    end;

    local procedure IsChildLine(Line: Record "Service Line"): Boolean
    var
        ParentLine: Record "Service Line";
    begin
        if Line."Parent Item Code" = '' then
            exit(false);
        ParentLine.SetRange("Document Type", Line."Document Type");
        ParentLine.SetRange("Document No.", Line."Document No.");
        ParentLine.SetRange("No.", Line."Parent Item Code");
        ParentLine.SetRange("Parent Item", true);
        exit(not ParentLine.IsEmpty());
    end;

    local procedure ChildAmount(ParentLine: Record "Service Line"): Decimal
    var
        ChildLine: Record "Service Line";
        Total: Decimal;
    begin
        ChildLine.SetRange("Document Type", ParentLine."Document Type");
        ChildLine.SetRange("Document No.", ParentLine."Document No.");
        ChildLine.SetRange("Parent Item Code", ParentLine."No.");
        if ChildLine.FindSet() then
            repeat
                Total += NetAmount(ChildLine);
            until ChildLine.Next() = 0;
        exit(Total);
    end;
    //Tyagi End

    local procedure GetGST(Line: Record "Service Line"; ComponentName: Text; var Per: Decimal; var Amt: Decimal)
    var
        TaxComponent: Record "Tax Component";
        TaxValue: Record "Tax Transaction Value";
    begin
        Per := 0;
        Amt := 0;
        TaxComponent.SetRange("Tax Type", 'GST');
        TaxComponent.SetRange(Name, ComponentName);
        if not TaxComponent.FindFirst() then
            exit;

        TaxValue.SetRange("Tax Record ID", Line.RecordId());
        TaxValue.SetRange("Tax Type", 'GST');
        TaxValue.SetRange("Value Type", TaxValue."Value Type"::COMPONENT);
        TaxValue.SetRange("Value ID", TaxComponent.ID);
        if TaxValue.FindFirst() then begin
            Per := TaxValue.Percent;
            Amt := TaxValue.Amount;
        end;
    end;

    local procedure AmountInWords(Amount: Decimal): Text
    var
        Rupees, Paise : Integer;
    begin
        Amount := Round(Amount, 0.01);
        Rupees := Round(Amount, 1, '<');
        Paise := Round((Amount - Rupees) * 100, 1);
        exit('Rupee ' + ZeroCheck(Rupees) + ' And ' + ZeroCheck(Paise) + ' Only');
    end;

    local procedure ZeroCheck(Number: Integer): Text
    begin
        if Number = 0 then
            exit('Zero');
        exit(NumberToWords(Number));
    end;

    local procedure NumberToWords(Number: Integer): Text
    begin
        if Number >= 10000000 then
            exit(Join(NumberToWords(Number div 10000000) + ' Crore', NumberToWords(Number mod 10000000)));
        if Number >= 100000 then
            exit(Join(NumberToWords(Number div 100000) + ' Lakh', NumberToWords(Number mod 100000)));
        if Number >= 1000 then
            exit(Join(NumberToWords(Number div 1000) + ' Thousand', NumberToWords(Number mod 1000)));
        if Number >= 100 then
            exit(Join(Ones[Number div 100] + ' Hundred', NumberToWords(Number mod 100)));
        if Number >= 20 then
            if Number mod 10 = 0 then
                exit(Tens[Number div 10])
            else
                exit(Tens[Number div 10] + ' ' + Ones[Number mod 10]);
        if Number > 0 then
            exit(Ones[Number]);
    end;

    local procedure Join(First: Text; Second: Text): Text
    begin
        if Second = '' then
            exit(First);
        exit(First + ' ' + Second);
    end;

    local procedure InitWords()
    var
        List: Text;
        i: Integer;
    begin
        List := 'One,Two,Three,Four,Five,Six,Seven,Eight,Nine,Ten,Eleven,Twelve,Thirteen,Fourteen,Fifteen,Sixteen,Seventeen,Eighteen,Nineteen';
        for i := 1 to 19 do
            Ones[i] := SelectStr(i, List);
        List := 'Ten,Twenty,Thirty,Forty,Fifty,Sixty,Seventy,Eighty,Ninety';
        for i := 1 to 9 do
            Tens[i] := SelectStr(i, List);
    end;
}
