'use strict';
// Offline operations fixture. Inputs must already be independently reconciled.
// This function never writes a wallet, initiates a payout, or proves real funds.
const fields=['clearedProviderCash','outstandingRewards','reservedWithdrawals','payoutFees','chargebackReserve','operatingReserve'];
const MAX_CENTS=100_000_000_000;
function assessCapacity(input){
 if(!input||input.currency!=='USD'||input.fixture!==true)throw Error('USD sandbox only');
 for(const k of fields)if(!Number.isSafeInteger(input[k])||input[k]<0||input[k]>MAX_CENTS)throw Error('Invalid integer amount: '+k);
 // Available user balances and reserved requests are distinct liabilities; do
 // not enter the same obligation in both. Unreceived invoices are excluded.
 const liabilities=input.outstandingRewards+input.reservedWithdrawals;
 const buffer=input.payoutFees+input.chargebackReserve+input.operatingReserve;
 const required=liabilities+buffer;
 const shortfall=Math.max(0,required-input.clearedProviderCash);
 return Object.freeze({currency:'USD',fixture:true,liabilities,buffer,required,shortfall,surplus:Math.max(0,input.clearedProviderCash-required),fullyCovered:shortfall===0,productionPayoutAllowed:false});
}
module.exports={assessCapacity};
