import { runWorkflow } from './openai_theme_agent.mjs';

async function main(){
  const sample = {
    input_as_text: `Reflection 1: I keep returning to the idea of growth—learning new skills feels exciting but also overwhelming.

Reflection 2: I'm torn between stability at work and the itch to change careers; sometimes I want to stay safe, other times I crave novelty.

Reflection 3: Practice helps, but I get impatient; patience and progress feel at odds.

Reflection 4: I often think about relationships and boundaries—wanting closeness while fearing loss of autonomy.`
  };

  try{
    const out = await runWorkflow(sample);
    console.log('AGENT OUTPUT:', out.output_text);
  }catch(e){
    console.error('Agent run failed:', e);
    process.exit(1);
  }
}

main();
