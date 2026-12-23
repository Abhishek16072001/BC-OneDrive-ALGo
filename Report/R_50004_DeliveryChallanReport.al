report 50004 "Delivery Challan Report"
{
    Caption = 'Delivery Challan Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/DeliveryChallan.rdl';

    dataset
    {
        dataitem(ShipHeader; "Sales Shipment Header")
        {
            RequestFilterFields = "No.";

            column(Logo; CompInfo.Picture) { }
            column(CompName; CompInfo.Name) { }
            column(CompText; CompText) { }
            column(DocNo; "No.") { }
            column(PostDate; FormatDate("Posting Date")) { }
            column(Warehouse; Location.Name) { }
            column(PONo; "External Document No.") { }
            column(PayTerms; "Payment Terms Code") { }
            column(OrderDate; FormatDate("Order Date")) { }
            column(FOB; "Shipment Method Code") { }
            column(SalesRep; SalesPerson.Name) { }
            column(Waybill; "Package Tracking No.") { }
            column(ShipVia; ShippingAgent.Name) { }
            column(ShipDate; FormatDate("Shipment Date")) { }
            column(ShipText; ShipText) { }
            column(BillText; BillText) { }
            column(ContactName; "Ship-to Contact") { }
            column(ContactNo; ContactNo) { }
            column(OrderType; "Sales Order Types") { }
            column(RemarksTxt; RemarksTxt) { }
            column(SerialTxt; SerialTxt) { }
            column(LotTxt; LotTxt) { }
            column(CommentsTxt; CommentsTxt) { }
            column(WhsAddress; WhsAddress) { }
            column(InvoiceNo; InvoiceNo) { }

            dataitem(ShipLine; "Sales Shipment Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.") where(Type = const(Item), Quantity = filter(<> 0));

                column(LineNoTxt; Format(SrNo)) { }
                column(ItemText; "No." + '   ' + Description) { }
                column(Price; FormatAmt("Unit Price")) { }
                column(OrdQty; Format(OrderedQty)) { }
                column(ShipQty; Format(Quantity)) { }
                column(BackQty; Format(BackQty)) { }
                column(UOM; "Unit of Measure Code") { }

                trigger OnAfterGetRecord() //
                begin
                    SrNo += 1;

                    OrderedQty := Quantity;
                    if SalesLine.Get(SalesLine."Document Type"::Order, "Order No.", "Order Line No.") then
                        OrderedQty := SalesLine.Quantity;

                    BackQty := OrderedQty - Quantity;
                    if BackQty < 0 then
                        BackQty := 0;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                SrNo := 0;

                if not Location.Get("Location Code") then
                    Clear(Location);
                if not SalesPerson.Get("Salesperson Code") then
                    Clear(SalesPerson);
                if not ShippingAgent.Get("Shipping Agent Code") then
                    Clear(ShippingAgent);

                FillAddresses();
                FillContact();
                FillTracking();
                FillComments();
                FillInvoiceNo();
                FillOrderType();
            end;
        }
    }

    trigger OnPreReport() //
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);

        CompText := '';
        AddLine(CompText, CompInfo.Address);
        AddLine(CompText, CompInfo."Address 2");
        AddLine(CompText, CompInfo.City + ' ' + CompInfo."Post Code");
        AddLine(CompText, 'GSTIN : ' + CompInfo."GST Registration No.");
    end;

    var
        CompInfo: Record "Company Information";
        Location: Record Location;
        SalesPerson: Record "Salesperson/Purchaser";
        ShippingAgent: Record "Shipping Agent";
        SalesLine: Record "Sales Line";
        CompText, ShipText, BillText, ContactNo, OrderType : Text;
        RemarksTxt, SerialTxt, LotTxt, CommentsTxt, WhsAddress, InvoiceNo : Text;
        SrNo: Integer;
        OrderedQty, BackQty : Decimal;

    local procedure FillAddresses() //
    begin
        ShipText := '';
        AddLine(ShipText, ShipHeader."Ship-to Name");
        AddLine(ShipText, ShipHeader."Ship-to Name 2");
        AddLine(ShipText, ShipHeader."Ship-to Address");
        AddLine(ShipText, ShipHeader."Ship-to Address 2");
        AddLine(ShipText, ShipHeader."Ship-to City" + ' ' + ShipHeader."Ship-to County");
        AddLine(ShipText, ShipHeader."Ship-to Post Code" + CountryName(ShipHeader."Ship-to Country/Region Code"));

        BillText := '';
        AddLine(BillText, ShipHeader."Bill-to Name");
        AddLine(BillText, ShipHeader."Bill-to Name 2");
        AddLine(BillText, ShipHeader."Bill-to Address");
        AddLine(BillText, ShipHeader."Bill-to Address 2");
        AddLine(BillText, ShipHeader."Bill-to City" + ' ' + ShipHeader."Bill-to County");
        AddLine(BillText, ShipHeader."Bill-to Post Code" + CountryName(ShipHeader."Bill-to Country/Region Code"));

        // - warehouse ka address (Location se)
        WhsAddress := '';
        AddLine(WhsAddress, CompInfo.Name);
        AddLine(WhsAddress, Location.Address);
        AddLine(WhsAddress, Location."Address 2");
        AddLine(WhsAddress, Location.City + ' ' + Location.County + ' ' + Location."Post Code");
    end;

    local procedure FillContact() //
    var
        Contact: Record Contact;
    begin
        ContactNo := '';
        if Contact.Get(ShipHeader."Sell-to Contact No.") then
            ContactNo := Contact."Mobile Phone No.";

        RemarksTxt := '';
        // if (ShipHeader."Ship-to Contact" <> '') or (ContactNo <> '') then
        //     RemarksTxt := ShipHeader."Ship-to Contact" + ' - ' + ContactNo;//tyagicnmmyt
    end;

    // - 
    local procedure FillTracking()
    var
        ItemLedger: Record "Item Ledger Entry";
        Serials: List of [Text];
        Lots: List of [Text];
    begin
        ItemLedger.SetRange("Document Type", ItemLedger."Document Type"::"Sales Shipment");
        ItemLedger.SetRange("Document No.", ShipHeader."No.");
        if ItemLedger.FindSet() then
            repeat
                if (ItemLedger."Serial No." <> '') and not Serials.Contains(ItemLedger."Serial No.") then
                    Serials.Add(ItemLedger."Serial No.");
                if (ItemLedger."Lot No." <> '') and not Lots.Contains(ItemLedger."Lot No.") then
                    Lots.Add(ItemLedger."Lot No.");
            until ItemLedger.Next() = 0;

        SerialTxt := 'Serial Number : ' + JoinList(Serials);
        LotTxt := 'Lot Number : ' + JoinList(Lots);
    end;

    local procedure JoinList(Values: List of [Text]) Result: Text
    var
        Value: Text;
    begin
        foreach Value in Values do begin
            if Result <> '' then
                Result += ', ';
            Result += Value;
        end;
    end;

    local procedure FillComments() //
    var
        CommentLine: Record "Sales Comment Line";
    begin
        CommentsTxt := '';
        CommentLine.SetRange("Document Type", CommentLine."Document Type"::Shipment);
        CommentLine.SetRange("No.", ShipHeader."No.");
        CommentLine.SetRange("Document Line No.", 0);
        if CommentLine.FindSet() then
            repeat
                AddLine(CommentsTxt, CommentLine.Comment);
            until CommentLine.Next() = 0;
    end;

    // - 
    local procedure FillInvoiceNo()
    var
        InvoiceHeader: Record "Sales Invoice Header";
    begin
        InvoiceNo := '';
        if ShipHeader."Order No." = '' then
            exit;
        InvoiceHeader.Reset();
        InvoiceHeader.SetRange("Order No.", ShipHeader."Order No.");
        if InvoiceHeader.FindLast() then
            InvoiceNo := InvoiceHeader."No.";
    end;

    local procedure FillOrderType() //
    var
        SalesHeader: Record "Sales Header";
    begin
        OrderType := '';
        if SalesHeader.Get(SalesHeader."Document Type"::Order, ShipHeader."Order No.") then
            OrderType := Format(SalesHeader."Sales Order Types");
    end;

    local procedure CountryName(CountryCode: Code[10]): Text
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CountryCode) then
            exit(Country.Name);
    end;

    local procedure AddLine(var FullText: Text; NewLine: Text)
    var
        LF: Char;
    begin
        if DelChr(NewLine, '=', ' ') = '' then
            exit;
        LF := 10;
        if FullText <> '' then
            FullText += Format(LF);
        FullText += NewLine;
    end;

    local procedure FormatDate(D: Date): Text
    begin
        exit(UpperCase(Format(D, 0, '<Day,2>-<Month Text,3>-<Year4>')));
    end;

    local procedure FormatAmt(Amt: Decimal): Text
    begin
        exit(Format(Amt, 0, '<Precision,2:2><Standard Format,2>'));
    end;
}
