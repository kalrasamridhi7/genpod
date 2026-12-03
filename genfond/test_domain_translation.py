import logging
from lark import logger
from pddl import parse_domain, parse_problem
from pddl.formatter import domain_to_string, problem_to_string

from genfond.util import parse_hidden_state_predicates
from .state_space_generator import generate_state_space
from .ground import ground_sensing_models, ground_domain_predicates, ground
from .translate_domain import K_Translator
    
logger = logging.getLogger('genfond.test_domain_translation')
logging.basicConfig(level=logging.DEBUG, filename='output1.log', filemode='w')

def main():
    logger.info("test_domain_translation executed as script")
    domain = parse_domain("domains/partially-observable-deterministic/omelette/d.pddl")
    #domain = parse_domain("domains/partially-observable-deterministic/localize/d.pddl")
    problem = parse_problem("domains/partially-observable-deterministic/omelette/p3.pddl")
    #problem = parse_problem("domains/partially-observable-deterministic/localize/p5.pddl")
    hidden_predicates = parse_hidden_state_predicates(["domains/partially-observable-deterministic/omelette/p3_hidden.pddl"])
    #hidden_predicates = None
    #hidden_predicates = parse_hidden_state_predicates(["domains/partially-observable-deterministic/localize/p5_hidden.pddl"])
    k_translator = K_Translator(domain, [problem], hidden_predicates)
    translated_domain = k_translator.translated_domain
    graph = generate_state_space(translated_domain, k_translator.translated_problems[2])
    print(f"Generated state space with {len(graph.nodes)} nodes")
    return 0


if __name__ == "__main__":
    main()