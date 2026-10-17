with Hub;
with Logger;
with Ada.Calendar;
use Ada.Calendar;
package body Unloading is
   task body Unloading_Task is
      --  Had to make access type for truck to change products amount
      Current_Delivery : Truck.Truck_Access;
      Has_Delivery : Boolean := False;
      Temp_Amount : Natural;
      Remaining_Amount : Natural := 0;
      Full_Amount : Natural;
      Next_Pull : Time := Clock + 2.0;
      Finish : Boolean := False;
      Started : Boolean := False;
      Closed : Boolean := False;
      Given : Natural := 0;
   begin
      while not Finish loop
         select
            accept GetStatus (OutStatus : out Unloader_Status) do
               OutStatus.ID := ID;
               OutStatus.Remaining_Amount := Remaining_Amount;
               OutStatus.Has_Delivery := Has_Delivery;
               OutStatus.Started := Started;
            end GetStatus;
         or
            when not Has_Delivery =>
               accept New_Delivery (New_Delivery : Truck.Truck_Access) do
                  Current_Delivery := New_Delivery;
                  Full_Amount := New_Delivery.Amount;
                  Has_Delivery := True;
                  Started := False;
                  Closed := False;
               end New_Delivery;
               Logger.Log (Module => 1, Sender => "Unloading" &
               Unloader_Id'Image (ID),
               Message => "Assigned delivery from truck" &
               Truck_Id'Image (Current_Delivery.ID));
         or
            accept Take (Max_Amount : Positive; Amount_Taken : out Natural;
            Finished : out Boolean) 
            do
               Amount_Taken := Natural'Min (Max_Amount, Remaining_Amount);
               Remaining_Amount := Remaining_Amount - Amount_Taken;
               Finished := Closed and then Remaining_Amount = 0;
               Given := Amount_Taken;
            end Take;
            if Given > 0 then
               Logger.Log (Module => 1, Sender => "Unloading" &
               Unloader_Id'Image (ID),
               Message => "Gave " & Positive'Image (Given) &
               " of " & Product_Type'Image (Current_Delivery.Product) &
               " to robot");
            end if;
         or
            accept Kill do
               Finish := True;
            end Kill;
         or
            delay until Next_Pull;
            Next_Pull := Clock + 2.0;
            if Has_Delivery and then not Started then
               begin
                  select
                     Current_Delivery.Start_Unloading;
                     Started := True;
                     Hub.Hub_Task.Increase_Max (Count => Current_Delivery.Amount);
                     Logger.Log (Module => 1, Sender => "Unloading" &
                     Unloader_Id'Image (ID),
                     Message => "Starting to unload truck" &
                     Truck_Id'Image (Current_Delivery.ID));
                  or
                     delay 0.1;
                  end select;
               exception
                  when Tasking_Error => Has_Delivery := False;
               end;
            elsif Has_Delivery then
               begin
                  Current_Delivery.Check_Amount (Temp_Amount);
               exception
                  when Tasking_Error => Temp_Amount := 0;
               end;
               if Temp_Amount > 0 then
                  if Temp_Amount >= Hand_Size then
                     Current_Delivery.Give_Product (Amount_Taken => Hand_Size);
                     Remaining_Amount := Remaining_Amount + Hand_Size;
                     Logger.Log (Module => 1, Sender => "Unloading" &
                     Unloader_Id'Image (ID),
                     Message => "Taking " &
                     Product_Type'Image (Current_Delivery.Product)
                     & " x " & Positive'Image (Hand_Size) & ". Now have " &
                     Natural'Image (Remaining_Amount));
                  else
                     Current_Delivery.Give_Product (
                        Amount_Taken => Positive (Temp_Amount));
                     Remaining_Amount := Remaining_Amount + Temp_Amount;
                     Logger.Log (Module => 1, Sender => "Unloading" &
                     Unloader_Id'Image (ID),
                     Message => "Taking " &
                     Product_Type'Image (Current_Delivery.Product)
                     & " x " & Positive'Image (Temp_Amount) & ". Now have " &
                     Natural'Image (Remaining_Amount));
                  end if;
               else
                  Has_Delivery := False;
                  Closed := True;
                  Logger.Log (Module => 1, Sender => "Unloading" &
                  Unloader_Id'Image (ID),
                  Message => "Closing delivery from truck " &
                  Truck_Id'Image (Current_Delivery.ID));
               end if;
            elsif Remaining_Amount = 0 then
               Logger.Log (Module => 1, Sender => "Unloading" &
               Unloader_Id'Image (ID),
               Message => "Waiting for new delivery");
            end if;
         end select;
      end loop;
   end Unloading_Task;
end Unloading;