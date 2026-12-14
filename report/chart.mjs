// GitHub can display this chart directly in Markdown. Every bar starts at zero.
export function planChart(scenarios) {
  const cases = ['Central', '2025 mix', '18 referral wins', '2025 mix with cap']
    .map(name => scenarios.find(row => row.scenario === name));
  const maxValue = Math.max(...cases.map(row => row.expected_acv_eur));
  const rows = cases.map((row, i) => {
    const y = 113 + 44*i + (i >= 2 ? 52 : 0);
    const color = i % 2 === 0 ? '#00786b' : '#879fa9';
    const width = (425 * row.expected_acv_eur / maxValue).toFixed(2);
    const value = '€' + (row.expected_acv_eur / 1000000).toFixed(2) + 'm';
    return `<g transform="translate(0 ${y})">
    <text x="36" y="19">${row.mix === 'Proposed' ? 'Proposed plan' : '2025 shares'}</text>
    <rect x="244" width="${width}" height="23" rx="3" fill="${color}"/>
    <text x="807" y="19" text-anchor="end" font-weight="bold">${value}</text>
    <text x="949" y="19" text-anchor="end">${row.expected_wins}</text>
  </g>`;
  });
  return `<svg xmlns="http://www.w3.org/2000/svg" width="990" height="340" viewBox="0 0 990 340" role="img" aria-labelledby="title description">
  <title id="title">Projected annual contract value for two ways of spending €1.5 million</title>
  <desc id="description">Bars show the subscription value of new contracts for two channel mixes, with and without a limit on hotel referrals. Customer counts appear on the right.</desc>
  <rect width="990" height="340" rx="15" fill="#f3f6f5"/>
  <g font-family="Arial, Helvetica, sans-serif" font-size="21" fill="#12323a">
    <text x="36" y="44" font-size="27" font-weight="bold">Annual contract value on a €1.5m budget</text>
    <g font-size="17" font-weight="bold" fill="#486069">
      <text x="36" y="88">No referral cap</text>
      <text x="807" text-anchor="end" y="88">Annual value</text>
      <text x="949" text-anchor="end" y="88">Customers</text>
      <text x="36" y="228">Hotel referrals capped at 18 customers</text>
    </g>
    <path d="M36 197H951" stroke="#cad8d8"/>
    ${rows.join('\n    ')}
  </g>
</svg>\n`;
}
