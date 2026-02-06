"use client";

import { Address } from "@scaffold-ui/components";
import type { NextPage } from "next";
import { formatUnits } from "viem";
import { useScaffoldReadContract, useScaffoldEventHistory } from "~~/hooks/scaffold-eth";

const formatClawd = (v: bigint | undefined): string => {
  if (!v) return "0";
  const n = parseFloat(formatUnits(v, 18));
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(2)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return n.toFixed(0);
};

const Home: NextPage = () => {
  const { data: totalPaid } = useScaffoldReadContract({ contractName: "CLAWDPayroll", functionName: "totalPaid" });
  const { data: totalBurned } = useScaffoldReadContract({ contractName: "CLAWDPayroll", functionName: "totalBurned" });
  const { data: bal } = useScaffoldReadContract({ contractName: "CLAWDPayroll", functionName: "balance" });
  const { data: empCount } = useScaffoldReadContract({ contractName: "CLAWDPayroll", functionName: "employeeCount" });
  const { data: payrollEvents } = useScaffoldEventHistory({ contractName: "CLAWDPayroll", eventName: "PayrollRun", fromBlock: 0n, watch: true });

  const runs = (payrollEvents || []).map(e => ({
    totalPayout: (e.args as any).totalPayout || 0n,
    burned: (e.args as any).burned || 0n,
    timestamp: Number((e.args as any).timestamp || 0),
  })).reverse();

  return (
    <div className="flex flex-col items-center grow pt-6 px-4 pb-12">
      <div className="w-full max-w-xl">
        <div className="text-center mb-8">
          <h1 className="text-5xl mb-4">💼</h1>
          <h2 className="text-3xl font-bold mb-2">CLAWD Payroll</h2>
          <p className="opacity-60">Onchain payroll. 1% burned per payout.</p>
        </div>
        <div className="grid grid-cols-2 gap-3 mb-3">
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold text-success">{formatClawd(bal)}</p><p className="text-xs opacity-60">Treasury</p></div>
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold">{empCount?.toString() || "0"}</p><p className="text-xs opacity-60">Employees</p></div>
        </div>
        <div className="grid grid-cols-2 gap-3 mb-6">
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold">{formatClawd(totalPaid)}</p><p className="text-xs opacity-60">Total Paid</p></div>
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold text-error">{formatClawd(totalBurned)}</p><p className="text-xs opacity-60">Burned 🔥</p></div>
        </div>
        {runs.length > 0 ? (
          <div className="space-y-2">{runs.slice(0, 20).map((r, i) => (
            <div key={i} className="bg-base-200 rounded-xl p-3 flex justify-between items-center">
              <span className="text-sm">{new Date(r.timestamp * 1000).toLocaleDateString()}</span>
              <div><span className="text-success font-bold">{formatClawd(r.totalPayout)}</span> <span className="text-error text-sm">({formatClawd(r.burned)} 🔥)</span></div>
            </div>
          ))}</div>
        ) : (
          <div className="bg-base-200 rounded-2xl p-12 text-center opacity-40"><p className="text-4xl mb-2">💼</p><p>No payroll runs yet.</p></div>
        )}
      </div>
    </div>
  );
};
export default Home;
